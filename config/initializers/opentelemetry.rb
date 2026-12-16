require "opentelemetry/sdk"

OpenTelemetry::SDK.configure do |c|
  c.service_name = "shipment_webhook_tracker"
end
