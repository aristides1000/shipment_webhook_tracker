# frozen_string_literal: true

module Carriers
  # Interface Segregation: contrato exclusivo para cotización
  module QuotingContract
    def fetch_rate(origin_zip:, destination_zip:, billable_weight_kg:)
      raise NotImplementedError
    end
  end

  class BaseAdapter
    include QuotingContract

    def initialize(circuit_breaker: Resilience::CircuitBreaker.new(self.class.name))
      @circuit_breaker = circuit_breaker
    end

    protected

    def http_client(base_url)
      Faraday.new(url: base_url) do |f|
        f.options.open_timeout = 2
        f.options.timeout = 3
        f.request :retry, max: 2, interval: 0.2, backoff_factor: 2
        f.request :json
        f.response :json
      end
    end

    def safe_call(carrier_name, &)
      @circuit_breaker.call(&)
    rescue Resilience::CircuitOpenError, Faraday::Error => e
      Rails.logger.warn({ event: 'carrier_unavailable', carrier: carrier_name, reason: e.class.name }.to_json)
      nil
    end
  end
end
