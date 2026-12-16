class Rack::Attack
  throttle("quotes/ip", limit: 20, period: 1.minute) do |req|
    req.ip if req.path == "/api/v1/quotes" && req.post?
  end

  self.throttled_responder = lambda do |_request|
    [
      429,
      { "Content-Type" => "application/json", "Retry-After" => "60" },
      [{ error: "rate_limit_exceeded", message: "Too many quote requests. Try again in 60s." }.to_json]
    ]
  end
end
