# frozen_string_literal: true

quote = Quote.find_or_create_by!(origin_zip: '44100', destination_zip: '64000') do |q|
  q.weight_kg = 2.0
  q.volumetric_weight_kg = 1.2
  q.billable_weight_kg = 2.0
  q.rates_payload = [
    { 'carrier' => 'Estafeta', 'service_level' => 'Terrestre', 'price' => 145.00, 'estimated_days' => 5 },
    { 'carrier' => 'FedEx', 'service_level' => 'Standard Overnight', 'price' => 195.00, 'estimated_days' => 1 }
  ]
end

Shipment.find_or_create_by!(tracking_number: 'TRK-DEMO01') do |s|
  s.quote = quote
  s.carrier = 'Estafeta'
  s.service_level = 'Terrestre'
  s.recipient_email = 'practica@skydropx.local'
  s.price = 145.00
  s.status = 'created'
end
