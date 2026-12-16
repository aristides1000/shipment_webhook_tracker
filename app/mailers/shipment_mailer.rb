# frozen_string_literal: true

class ShipmentMailer < ApplicationMailer
  default from: ENV.fetch('MAILER_FROM', 'notifications@shipment-tracker.local')

  def status_updated(shipment, event)
    @shipment = shipment
    @event = event
    mail(
      to: @shipment.recipient_email,
      subject: "Envío #{@shipment.tracking_number}: #{@event.status.humanize}"
    )
  end
end
