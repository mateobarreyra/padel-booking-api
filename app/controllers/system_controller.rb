class SystemController < ApplicationController
  # GET /health
  def health
    inicio = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    ActiveRecord::Base.connection.execute("SELECT 1")
    latencia_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - inicio) * 1000).round(2)

    render json: {
      status: "ok",
      service: "padel-booking-api",
      timestamp: Time.zone.now.iso8601,
      checks: {
        database: {
          status: "up",
          latency_ms: latencia_ms
        }
      }
    }, status: :ok
  rescue StandardError => e
    render json: {
      status: "degraded",
      service: "padel-booking-api",
      timestamp: Time.zone.now.iso8601,
      checks: {
        database: {
          status: "down",
          error: e.message
        }
      }
    }, status: :service_unavailable
  end

  # GET /metrics
  def metrics
    render plain: PrometheusMetricsMiddleware.render_metrics,
           content_type: "text/plain; version=0.0.4; charset=utf-8",
           status: :ok
  end
end