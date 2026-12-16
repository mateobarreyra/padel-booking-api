---

## Capítulo 6: Observabilidad (`/health`, Métricas Prometheus, Logs JSON) y Dockerización Completa

En esta sexta y última etapa se incorporó la capa de observabilidad lista para producción (salud del servicio, métricas HTTP y de dominio, y trazabilidad en JSON) junto con la containerización completa del stack mediante **Docker Compose**.

### 1. Arquitectura de Observabilidad

* **Healthcheck Activo (`GET /health`):** Ejecuta una consulta real (`SELECT 1`) contra PostgreSQL, mide la latencia de respuesta en milisegundos y responde `200 OK` (`status: "ok"`) o `503 Service Unavailable` (`status: "degraded"`) en caso de pérdida de conectividad.
* **Métricas Prometheus (`GET /metrics` + `PrometheusMetricsMiddleware`):** Middleware Rack thread-safe (`Mutex`) que normaliza rutas dinámicas (`/:id`) y expone en formato estándar `text/plain; version=0.0.4`:
  * `http_requests_total` (contador por método, ruta y status HTTP).
  * `http_request_duration_seconds_sum` (suma de latencia en segundos).
  * `padel_canchas_activas_total` (gauge de canchas habilitadas).
  * `padel_reservas_total` (gauge de reservas desglosado por estado).
* **Logs Estructurados JSON (`config/initializers/structured_logging.rb`):** Suscripción a `process_action.action_controller` que emite cada petición en formato JSON con `timestamp` ISO-8601, `level`, `service`, `method`, `path`, `controller`, `action`, `status`, `duration_ms` y `db_runtime_ms` (excluyendo `/metrics` para evitar ruido).

### 2. Endpoints de Sistema (Capítulo 6)

| Método | Ruta | Acceso | Descripción |
| :--- | :--- | :--- | :--- |
| `GET` | `/health` | Público | Verifica conectividad y latencia de PostgreSQL (`200 OK` / `503 Service Unavailable`). |
| `GET` | `/metrics` | Público | Expone métricas HTTP y de negocio en formato compatible con Prometheus. |

### 3. Dockerización y Orquestación (`docker-compose.yml`)

El entorno de producción se empaqueta en tres servicios coordinados:

* **`db` (`postgres:16-alpine`):** Base de datos con volumen persistente (`padel_pgdata`) y *healthcheck* (`pg_isready`).
* **`api` (`Dockerfile` sobre `ruby:3.2-slim`):** Ejecuta `bundle exec rails db:prepare` al iniciar y levanta Puma en el puerto `3000`.
* **`prometheus` (`prom/prometheus:v2.53.0`):** Recolecta métricas de `api:3000/metrics` cada 15 segundos según `prometheus.yml`, accesible en el puerto `9090`.

```bash
# Levantar el stack completo
docker compose up --build -d

# Detener y limpiar contenedores y volúmenes
docker compose down -v