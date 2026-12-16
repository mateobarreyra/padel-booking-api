require "rails_helper"

RSpec.describe "Api::V1::Reportes", type: :request do
  let!(:admin) { User.create!(nombre: "Admin", email: "admin_rep@test.com", password: "Password123!", rol: "admin") }
  let!(:jugador) { User.create!(nombre: "Jugador", email: "jug_rep@test.com", password: "Password123!", rol: "jugador") }
  let!(:cancha) { Cancha.create!(nombre: "Cancha Central", superficie: "cesped_sintetico", techada: true, precio_hora: 24_200.0) }

  let(:admin_headers) { { "Authorization" => "Bearer #{JwtService.encode(user_id: admin.id, rol: admin.rol)}" } }
  let(:jugador_headers) { { "Authorization" => "Bearer #{JwtService.encode(user_id: jugador.id, rol: jugador.rol)}" } }

  before do
    Reserva.create!(
      user: jugador,
      cancha: cancha,
      inicio_at: Time.zone.parse("2026-12-15 18:00:00"),
      fin_at: Time.zone.parse("2026-12-15 19:00:00"),
      estado: "confirmado",
      monto_total: BigDecimal("24200.00"),
      iva: BigDecimal("4200.00")
    )
  end

  it "permite al admin obtener el cierre financiero mensual en JSON, CSV y PDF" do
    get "/api/v1/reportes/facturacion", params: { anio: 2026, mes: 12 }, headers: admin_headers
    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body.dig("data", "totales", "bruto")).to eq(24_200.0)
    expect(body.dig("data", "totales", "iva_21")).to eq(4_200.0)

    get "/api/v1/reportes/facturacion", params: { anio: 2026, mes: 12, formato: "csv" }, headers: admin_headers
    expect(response).to have_http_status(:ok)
    expect(response.content_type).to include("text/csv")
    expect(response.body).to include("TOTAL PERIODO 2026-12")

    get "/api/v1/reportes/facturacion", params: { anio: 2026, mes: 12, formato: "pdf" }, headers: admin_headers
    expect(response).to have_http_status(:ok)
    expect(response.content_type).to include("application/pdf")
    expect(response.body.byteslice(0, 4)).to eq("%PDF")
  end

  it "deniega el reporte a un usuario con rol jugador (403 Forbidden)" do
    get "/api/v1/reportes/facturacion", params: { anio: 2026, mes: 12 }, headers: jugador_headers
    expect(response).to have_http_status(:forbidden)
  end
end