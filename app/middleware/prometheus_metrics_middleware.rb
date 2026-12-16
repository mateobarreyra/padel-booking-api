require "mutex_m"

class PrometheusMetricsMiddleware
  MUTEX = Mutex.new
  REQUEST_COUNTS = Hash.new(0)
  REQUEST_DURATIONS = Hash.new(0.0)

  def initialize(app)
    @app = app
  end

  def call(env)
    path = env["PATH_INFO"].to_s
    return @app.call(env) if path == "/metrics"

    inicio = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    status, headers, response = @app.call(env)
    duracion = Process.clock_gettime(Process::CLOCK_MONOTONIC) - inicio

    metodo = env["REQUEST_METHOD"].to_s
    ruta_normalizada = normalizar_ruta(path)

    MUTEX.synchronize do
      key = [metodo, ruta_normalizada, status.to_s]
      REQUEST_COUNTS[key] += 1
      REQUEST_DURATIONS[key] += duracion
    end

    [status, headers, response]
  end

  def self.render_metrics
    lines = []
    lines << "# HELP http_requests_total Total de peticiones HTTP procesadas por la API"
    lines << "# TYPE http_requests_total counter"

    MUTEX.synchronize do
      REQUEST_COUNTS.each do |(method, path, status), count|
        lines << %(http_requests_total{method="#{method}",path="#{path}",status="#{status}"} #{count})
      end

      lines << "# HELP http_request_duration_seconds_sum Suma de latencia de peticiones HTTP en segundos"
      lines << "# TYPE http_request_duration_seconds_sum counter"
      REQUEST_DURATIONS.each do |(method, path, status), sum|
        lines << %(http_request_duration_seconds_sum{method="#{method}",path="#{path}",status="#{status}"} #{sum.round(6)})
      end
    end

    lines << "# HELP padel_canchas_activas_total Cantidad de canchas activas habilitadas"
    lines << "# TYPE padel_canchas_activas_total gauge"
    lines << "padel_canchas_activas_total #{Cancha.where(activa: true).count}"

    lines << "# HELP padel_reservas_total Cantidad de reservas por estado"
    lines << "# TYPE padel_reservas_total gauge"
    Reserva::ESTADOS.each do |estado|
      lines << %(padel_reservas_total{estado="#{estado}"} #{Reserva.where(estado: estado).count})
    end

    "#{lines.join("\n")}\n"
  end

  def self.reset!
    MUTEX.synchronize do
      REQUEST_COUNTS.clear
      REQUEST_DURATIONS.clear
    end
  end

  private

  def normalizar_ruta(path)
    path.gsub(%r{/\d+}, "/:id")
  end
end