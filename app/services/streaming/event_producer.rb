# frozen_string_literal: true

module Streaming
  class EventProducer
    def self.publish(topic:, key:, payload:)
      message = {
        topic: topic,
        key: key,
        trace_id: Current.trace_id,
        published_at: Time.current.iso8601,
        payload: payload
      }
      Rails.logger.info({ event: 'event_stream_published', message: message }.to_json)
      message
    end
  end
end
