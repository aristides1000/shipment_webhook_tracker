# frozen_string_literal: true

module Api
  module V1
    class QuotesController < ApplicationController
      def create
        quote = Quoting::ConcurrentQuoter.new.call(quote_params)
        return render json: { error: 'invalid_parameters' }, status: :unprocessable_content if quote.nil?

        render json: quote, status: :created
      end

      private

      def quote_params
        params.expect(
          quote: %i[origin_zip destination_zip length_cm width_cm height_cm weight_kg sort_by]
        )
      end
    end
  end
end
