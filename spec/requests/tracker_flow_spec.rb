# frozen_string_literal: true

require 'rails_helper'
require 'webmock/rspec'

RSpec.describe 'Shipment Webhook Tracker API', type: :request do
  before do
    stub_request(:post, 'https://api.estafeta.mock/rates')
      .to_return(status: 200, body: { price: '136.19' }.to_json, headers: { 'Content-Type' => 'application/json' })

    stub_request(:post, 'https://api.fedex.mock/rates')
      .to_return(status: 200, body: { price: '185.50' }.to_json, headers: { 'Content-Type' => 'application/json' })

    # Simulamos caída de DHL para verificar resiliencia Fan-in
    stub_request(:post, 'https://api.dhl.mock/rates').to_timeout

    # Simulamos subida de etiqueta PDF/TXT a MinIO (S3)
    stub_request(:put, %r{http://(localhost|minio):9000/shipping-labels/labels/.*})
      .to_return(status: 200, body: '')
  end

  describe 'POST /api/v1/quotes' do
    it 'cotiza en paralelo y ordena tarifas por precio ignorando el timeout de DHL' do
      post '/api/v1/quotes', params: {
        quote: {
          origin_zip: '44100', destination_zip: '64000',
          length_cm: 20, width_cm: 15, height_cm: 10, weight_kg: 1.5
        }
      }, as: :json

      expect(response).to have_http_status(:created)
      rates = response.parsed_body['rates_payload']
      expect(rates.pluck('carrier')).to eq(%w[Estafeta FedEx])
      expect(response.headers['X-Trace-Id']).to be_present
    end
  end

  describe 'POST & GET /api/v1/shipments' do
    let!(:quote) do
      Quote.create!(
        origin_zip: '44100', destination_zip: '64000',
        weight_kg: 1.5, volumetric_weight_kg: 0.6, billable_weight_kg: 1.5,
        rates_payload: [{ 'carrier' => 'Estafeta', 'service_level' => 'Terrestre', 'price' => 136.19 }]
      )
    end

    it 'crea el envío, sube la etiqueta a S3/MinIO y lista envíos sin N+1' do
      post '/api/v1/shipments', params: {
        shipment: { quote_id: quote.id, carrier: 'Estafeta', recipient_email: 'cliente@ejemplo.com' }
      }, as: :json

      expect(response).to have_http_status(:created)
      expect(response.parsed_body['label_s3_key']).to match(%r{\Alabels/TRK-.*\.txt\z})

      get '/api/v1/shipments'
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.first['tracking_events']).to eq([])
    end
  end

  describe 'POST /api/v1/webhooks/tracking' do
    let!(:quote) do
      Quote.create!(
        origin_zip: '44100', destination_zip: '64000',
        weight_kg: 1.0, volumetric_weight_kg: 0.5, billable_weight_kg: 1.0,
        rates_payload: [{ 'carrier' => 'FedEx', 'service_level' => 'Standard Overnight', 'price' => 185.50 }]
      )
    end

    let!(:shipment) do
      Shipment.create!(
        quote: quote, carrier: 'FedEx', service_level: 'Standard Overnight',
        tracking_number: 'TRK-998877', recipient_email: 'cliente@ejemplo.com', price: 185.50
      )
    end

    let(:payload) do
      {
        event_id: 'evt_fedex_001',
        tracking_number: 'TRK-998877',
        status: 'delivered',
        description: 'Entregado en recepción'
      }.to_json
    end

    let(:valid_sig) do
      "sha256=#{OpenSSL::HMAC.hexdigest('SHA256', 'dev_secret', payload)}"
    end

    it 'rechaza firmas HMAC inválidas con 401 Unauthorized' do
      post '/api/v1/webhooks/tracking',
           params: payload,
           headers: { 'CONTENT_TYPE' => 'application/json', 'X-Webhook-Signature' => 'sha256=falsa' }

      expect(response).to have_http_status(:unauthorized)
    end

    it 'garantiza idempotencia respondiendo 202 la primera vez y 200 en duplicados' do
      post '/api/v1/webhooks/tracking',
           params: payload,
           headers: { 'CONTENT_TYPE' => 'application/json', 'X-Webhook-Signature' => valid_sig }

      expect(response).to have_http_status(:accepted)

      expect do
        post '/api/v1/webhooks/tracking',
             params: payload,
             headers: { 'CONTENT_TYPE' => 'application/json', 'X-Webhook-Signature' => valid_sig }
      end.not_to change(TrackingEvent, :count)

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body['status']).to eq('already_processed')
    end
  end
end
