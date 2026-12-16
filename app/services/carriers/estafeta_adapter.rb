# frozen_string_literal: true

module Carriers
  class EstafetaAdapter < BaseAdapter
    BASE_URL = ENV.fetch('ESTAFETA_API_URL', 'https://api.estafeta.mock')

    def fetch_rate(origin_zip:, destination_zip:, billable_weight_kg:)
      safe_call('Estafeta') do
        res = http_client(BASE_URL).post('/rates',
                                         { origin: origin_zip, destination: destination_zip,
                                           weight: billable_weight_kg })
        return nil unless res.success?

        { carrier: 'Estafeta', service_level: 'Terrestre', price: BigDecimal(res.body['price'].to_s).round(2).to_f,
          estimated_days: 5 }
      end
    end
  end
end
