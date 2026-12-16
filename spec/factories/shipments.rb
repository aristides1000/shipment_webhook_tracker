# frozen_string_literal: true

FactoryBot.define do
  factory :shipment do
    quote { nil }
    carrier { 'MyString' }
    service_level { 'MyString' }
    tracking_number { 'MyString' }
    recipient_email { 'MyString' }
    price { '9.99' }
    status { 'MyString' }
    label_s3_key { 'MyString' }
  end
end
