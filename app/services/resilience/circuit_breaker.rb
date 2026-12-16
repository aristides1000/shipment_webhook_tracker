# frozen_string_literal: true

module Resilience
  class CircuitOpenError < StandardError; end

  class CircuitBreaker
    FAILURE_THRESHOLD = 3
    RECOVERY_TIMEOUT = 30

    def initialize(service_name)
      @service_name = service_name
      @failures = 0
      @opened_at = nil
    end

    def call
      raise CircuitOpenError, "Circuit open for #{@service_name}" if open?

      result = yield
      reset!
      result
    rescue StandardError => e
      record_failure!
      raise e
    end

    private

    def open?
      return false if @opened_at.nil?
      return false if Time.current - @opened_at > RECOVERY_TIMEOUT

      true
    end

    def record_failure!
      @failures += 1
      @opened_at = Time.current if @failures >= FAILURE_THRESHOLD
    end

    def reset!
      @failures = 0
      @opened_at = nil
    end
  end
end
