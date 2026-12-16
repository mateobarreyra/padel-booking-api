require "rails_helper"

RSpec.describe "Api::V1::Reservas", type: :request do
  let!(:jugador) do
    User.create!(nombre: "Mateo", email: "mateo@test.com", password: "Password123!", rol: "jugador")
  end

  let!(:cancha) do
    Cancha.create!(
      nombre: "Cancha Central",
      superficie: "cesped_sintetico",
      techada: true,
      precio_hora: 24_200.0,
      activa: true
    )
  end

  let(:headers) do
    {
      "Authorization" => "Bearer #{JwtService.encode(user_id: jugador.id, rol: jugador.rol)}",
      "Idempotency-Key" => "req-reserva-001"
    }
  end

  describe "POST /api/v1/reservas" do
    let(:payload) do
      {
        cancha_id: cancha.id,
        inicio_at: "2026-12-22T19:00:00-03:00",
        duracion_horas: 1
      }
    end

    it "crea la reserva (201) y responde idempotentemente (200) al repetir Idempotency-Key" do
      post "/api/v1/reservas", params: payload, headers: headers
      expect(response).to have_http_status(:created)
      primer_id = JSON.parse(response.body).dig("data", "id")

      # Reintento de red con la misma Idempotency-Key
      post "/api/v1/reservas", params: payload, headers: headers
      expect(response).to have_http_status(:ok)
      segundo_id = JSON.parse(response.body).dig("data", "id")

      expect(segundo_id).to eq(primer_id)
      expect(Reserva.count).to eq(1)
    end

    it "devuelve 409 Conflict si otro usuario intenta reservar una franja superpuesta" do
      post "/api/v1/reservas", params: payload, headers: headers
      expect(response).to have_http_status(:created)

      otro_jugador = User.create!(nombre: "Otro", email: "otro@test.com", password: "Password123!", rol: "jugador")
      otros_headers = { "Authorization" => "Bearer #{JwtService.encode(user_id: otro_jugador.id, rol: otro_jugador.rol)}" }

      post "/api/v1/reservas", params: payload, headers: otros_headers
      expect(response).to have_http_status(:conflict)
    end
  end
end