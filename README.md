# Shipment Webhook Tracker

API REST en Ruby on Rails 8 diseñada bajo arquitectura limpia y resiliente para cotización concurrente de envíos, almacenamiento de guías en S3/MinIO, recepción de webhooks idempotentes con HMAC-SHA256 y procesamiento asíncrono con Sidekiq.

## Arquitectura y Patrones Aplicados

- **Diseño SOLID:** Adaptadores desacoplados por paquetería (`EstafetaAdapter`, `FedexAdapter`, `DhlAdapter`) con segregación de interfaces (`QuotingContract`) e inyección de dependencias en `ConcurrentQuoter`.
- **Concurrencia y Resiliencia:** Cotización paralela mediante patrón *Fan-out / Fan-in* con `Thread.new`, reintentos exponenciales en Faraday y *Circuit Breaker* por proveedor.
- **Seguridad e Idempotencia:** Verificación criptográfica HMAC-SHA256 en tiempo constante (`secure_compare`), control de tráfico con `Rack::Attack`, políticas CORS y restricción única en PostgreSQL (`ActiveRecord::RecordNotUnique`) sobre `external_event_id`.
- **Almacenamiento y Eventos:** Subida de etiquetas a almacenamiento compatible con S3 (MinIO), modelos de eventos inmutables, procesamiento en segundo plano con Sidekiq + Redis y publicación de eventos estructurados (*Event-Driven*).
- **Observabilidad e Infraestructura:** Middleware personalizado con `X-Request-Id` y `X-Trace-Id`, OpenTelemetry SDK, detección de consultas N+1 con Bullet/`strict_loading`, Docker Compose, Nginx y manifiestos de Kubernetes (`/up`).

## Ejecución Local con Docker

```bash
docker compose up --build -d
docker compose exec web bundle exec rails db:prepare db:seed
bundle exec rspec
bundle exec rubocop
```