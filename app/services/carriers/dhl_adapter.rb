# frozen_string_literal: true

module Carriers
  class DhlAdapter < BaseAdapter
    BASE_URL = ENV.fetch('DHL_API_URL', 'https://api.dhl.mock')

    def fetch_rate(origin_zip:, destination_zip:, billable_weight_kg:)
      safe_call('DHL') do
        res = http_client(BASE_URL).post('/rates',
                                         { origin: origin_zip, destination: destination_zip,
                                           weight: billable_weight_kg })
        return nil unless res.success?

        { carrier: 'DHL', service_level: 'Express', price: BigDecimal(res.body['price'].to_s).round(2).to_f,
          estimated_days: 2 }
      end
    end
  end
end
