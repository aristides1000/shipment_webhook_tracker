# frozen_string_literal: true

FactoryBot.define do
  factory :tracking_event do
    shipment { nil }
    external_event_id { 'MyString' }
    status { 'MyString' }
    description { 'MyString' }
    occurred_at { '2026-12-16 09:26:01' }
    raw_payload { '' }
  end
end
