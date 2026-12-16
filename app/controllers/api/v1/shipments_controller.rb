# frozen_string_literal: true

module Api
  module V1
    class ShipmentsController < ApplicationController
      def index
        shipments = Shipment.includes(:tracking_events).strict_loading.order(created_at: :desc).limit(50)
        render json: shipments.as_json(include: :tracking_events), status: :ok
      end

      def create
        quote = Quote.find_by(id: shipment_params[:quote_id])
        return render json: { error: 'quote_not_found' }, status: :not_found if quote.nil?

        rate = quote.rates_payload.find { |r| r['carrier'] == shipment_params[:carrier] }
        return render json: { error: 'rate_not_found' }, status: :unprocessable_content if rate.nil?

        tracking = "TRK-#{SecureRandom.hex(5).upcase}"
        s3_key = Storage::LabelUploader.new.upload_label(tracking_number: tracking, content: "LABEL #{tracking}")

        shipment = Shipment.create!(
          quote: quote, carrier: rate['carrier'], service_level: rate['service_level'],
          price: rate['price'], recipient_email: shipment_params[:recipient_email],
          tracking_number: tracking, label_s3_key: s3_key
        )
        render json: shipment, status: :created
      end

      private

      def shipment_params
        params.expect(shipment: %i[quote_id carrier recipient_email])
      end
    end
  end
end
