# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Shipment, type: :model do
  it 'valida que el estado pertenezca a ALLOWED_STATUSES' do
    quote = Quote.create!(
      origin_zip: '44100', destination_zip: '64000',
      weight_kg: 1.0, volumetric_weight_kg: 0.5, billable_weight_kg: 1.0
    )
    shipment = described_class.new(
      quote: quote, carrier: 'Estafeta', service_level: 'Terrestre',
      tracking_number: 'TRK-TEST01', recipient_email: 'a@b.com', price: 100, status: 'inventado'
    )

    expect(shipment).not_to be_valid
  end
end
