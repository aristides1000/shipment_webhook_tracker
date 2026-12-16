# frozen_string_literal: true

require 'rails_helper'

RSpec.describe TrackingEvent, type: :model do
  it 'prohíbe modificar un evento histórico (almacenamiento inmutable)' do
    quote = Quote.create!(
      origin_zip: '44100', destination_zip: '64000',
      weight_kg: 1.0, volumetric_weight_kg: 0.5, billable_weight_kg: 1.0
    )
    shipment = Shipment.create!(
      quote: quote, carrier: 'Estafeta', service_level: 'Terrestre',
      tracking_number: 'TRK-TEST02', recipient_email: 'a@b.com', price: 100
    )
    event = described_class.create!(
      shipment: shipment, external_event_id: 'evt_immutable_1',
      status: 'in_transit', occurred_at: Time.current
    )

    expect { event.update!(status: 'delivered') }.to raise_error(ActiveRecord::ReadOnlyRecord)
  end
end
