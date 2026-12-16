# frozen_string_literal: true

FactoryBot.define do
  factory :quote do
    origin_zip { 'MyString' }
    destination_zip { 'MyString' }
    weight_kg { '9.99' }
    volumetric_weight_kg { '9.99' }
    billable_weight_kg { '9.99' }
    rates_payload { '' }
  end
end
