# frozen_string_literal: true

module Quoting
  class ConcurrentQuoter
    VOLUMETRIC_DIVISOR = BigDecimal('5000')

    def initialize(adapters: [Carriers::EstafetaAdapter.new, Carriers::FedexAdapter.new, Carriers::DhlAdapter.new])
      @adapters = adapters
    end

    def call(params)
      return nil if params[:origin_zip].blank? || params[:destination_zip].blank?

      weights = calculate_weights(params)
      rates = fetch_sorted_rates(params, weights[:billable])

      Quote.create!(
        origin_zip: params[:origin_zip],
        destination_zip: params[:destination_zip],
        weight_kg: weights[:physical],
        volumetric_weight_kg: weights[:volumetric],
        billable_weight_kg: weights[:billable],
        rates_payload: rates
      )
    end

    private

    def calculate_weights(params)
      physical = BigDecimal(params[:weight_kg].to_s)
      dimensions = %i[length_cm width_cm height_cm].map { |dim| BigDecimal(params[dim].to_s) }
      volumetric = (dimensions.reduce(:*) / VOLUMETRIC_DIVISOR).round(2)

      { physical: physical, volumetric: volumetric, billable: [physical, volumetric].max.round(2) }
    end

    def fetch_sorted_rates(params, billable_weight)
      threads = @adapters.map do |adapter|
        Thread.new do
          adapter.fetch_rate(
            origin_zip: params[:origin_zip],
            destination_zip: params[:destination_zip],
            billable_weight_kg: billable_weight.to_f
          )
        end
      end

      threads.filter_map(&:value).sort_by { |rate| rate[:price] }
    end
  end
end
