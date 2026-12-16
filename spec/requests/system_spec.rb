require "rails_helper"

RSpec.describe "Observabilidad (/health y /metrics)", type: :request do
  before { PrometheusMetricsMiddleware.reset! }

  it "responde 200 OK en GET /health verificando PostgreSQL" do
    get "/health"
    expect(response).to have_http_status(:ok)

    body = JSON.parse(response.body)
    expect(body["status"]).to eq("ok")
    expect(body.dig("checks", "database", "status")).to eq("up")
    expect(body.dig("checks", "database", "latency_ms")).to be >= 0
  end

  it "expone métricas HTTP y de negocio en formato Prometheus en GET /metrics" do
    get "/health"
    get "/metrics"

    expect(response).to have_http_status(:ok)
    expect(response.content_type).to include("text/plain")
    expect(response.body).to include('http_requests_total{method="GET",path="/health",status="200"} 1')
    expect(response.body).to include("padel_canchas_activas_total")
    expect(response.body).to include('padel_reservas_total{estado="confirmado"}')
  end
end