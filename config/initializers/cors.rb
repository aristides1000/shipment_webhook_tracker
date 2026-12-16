Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins ENV.fetch("ALLOWED_ORIGINS", "http://localhost:5173")
    resource "/api/*",
             headers: :any,
             methods: %i[get post options],
             expose: %w[X-Request-Id X-Trace-Id]
  end
end
