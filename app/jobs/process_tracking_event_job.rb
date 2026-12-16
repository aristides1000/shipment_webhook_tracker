# frozen_string_literal: true

class ProcessTrackingEventJob < ApplicationJob
  queue_as :default
  retry_on StandardError, wait: :polynomially_longer, attempts: 5

  def perform(tracking_event_id)
    event = TrackingEvent.includes(:shipment).find_by(id: tracking_event_id)
    return if event.nil?

    shipment = event.shipment
    shipment.update!(status: event.status)

    Streaming::EventProducer.publish(
      topic: 'shipments.tracking.updated',
      key: shipment.tracking_number,
      payload: { status: event.status, event_id: event.external_event_id }
    )

    ShipmentMailer.status_updated(shipment, event).deliver_later
  end
end
