require "rails_helper"

RSpec.describe "Ciclo de vida, disponibilidad y paginación", type: :request do
  let!(:admin) { User.create!(nombre: "Admin", email: "admin_fsm@test.com", password: "Password123!", rol: "admin") }
  let!(:jugador) { User.create!(nombre: "Jugador", email: "jug_fsm@test.com", password: "Password123!", rol: "jugador") }
  let!(:cancha) { Cancha.create!(nombre: "Cancha 1", superficie: "cesped_sintetico", techada: true, precio_hora: 24_000.0) }

  let(:admin_headers) { { "Authorization" => "Bearer #{JwtService.encode(user_id: admin.id, rol: admin.rol)}" } }
  let(:jugador_headers) { { "Authorization" => "Bearer #{JwtService.encode(user_id: jugador.id, rol: jugador.rol)}" } }

  it "permite al admin confirmar un turno y libera el horario al cancelarlo" do
    inicio = "2026-12-28T18:00:00-03:00"
    post "/api/v1/reservas", params: { cancha_id: cancha.id, inicio_at: inicio }, headers: jugador_headers
    reserva_id = JSON.parse(response.body).dig("data", "id")

    # Jugador no puede confirmar (403)
    patch "/api/v1/reservas/#{reserva_id}/confirmar", headers: jugador_headers
    expect(response).to have_http_status(:forbidden)

    # Admin confirma (200)
    patch "/api/v1/reservas/#{reserva_id}/confirmar", headers: admin_headers
    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body).dig("data", "estado")).to eq("confirmado")

    # Jugador cancela su turno (200)
    patch "/api/v1/reservas/#{reserva_id}/cancelar", headers: jugador_headers
    expect(response).to have_http_status(:ok)

    # El horario queda nuevamente libre en /disponibilidad
    get "/api/v1/canchas/#{cancha.id}/disponibilidad", params: { fecha: "2026-12-28" }, headers: jugador_headers
    slots = JSON.parse(response.body).dig("data", "slots")
    slot_18 = slots.find { |s| s["inicio_at"].include?("18:00:00") }
    expect(slot_18["disponible"]).to be(true)
  end
end