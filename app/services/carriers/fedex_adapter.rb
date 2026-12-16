# frozen_string_literal: true

module Carriers
  class FedexAdapter < BaseAdapter
    BASE_URL = ENV.fetch('FEDEX_API_URL', 'https://api.fedex.mock')

    def fetch_rate(origin_zip:, destination_zip:, billable_weight_kg:)
      safe_call('FedEx') do
        res = http_client(BASE_URL).post('/rates',
                                         { origin: origin_zip, destination: destination_zip,
                                           weight: billable_weight_kg })
        return nil unless res.success?

        { carrier: 'FedEx', service_level: 'Standard Overnight',
          price: BigDecimal(res.body['price'].to_s).round(2).to_f, estimated_days: 1 }
      end
    end
  end
end
