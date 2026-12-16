# frozen_string_literal: true

class RequestObservabilityMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    Current.request_id = env['HTTP_X_REQUEST_ID'] || SecureRandom.uuid
    Current.trace_id = env['HTTP_X_TRACE_ID'] || SecureRandom.hex(16)

    status, headers, body = @app.call(env)
    duration_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1000).round(2)

    headers['X-Request-Id'] = Current.request_id
    headers['X-Trace-Id'] = Current.trace_id

    Rails.logger.info({
      event: 'http_request', request_id: Current.request_id, trace_id: Current.trace_id,
      method: env['REQUEST_METHOD'], path: env['PATH_INFO'], status: status, duration_ms: duration_ms
    }.to_json)

    [status, headers, body]
  ensure
    Current.reset
  end
end
