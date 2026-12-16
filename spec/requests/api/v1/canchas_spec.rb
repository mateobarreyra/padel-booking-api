require "rails_helper"

RSpec.describe "Api::V1::Canchas", type: :request do
  let!(:admin) do
    User.create!(nombre: "Admin", email: "admin@test.com", password: "Password123!", rol: "admin")
  end

  let!(:jugador) do
    User.create!(nombre: "Jugador", email: "jugador@test.com", password: "Password123!", rol: "jugador")
  end

  let(:admin_headers) { { "Authorization" => "Bearer #{JwtService.encode(user_id: admin.id, rol: admin.rol)}" } }
  let(:jugador_headers) { { "Authorization" => "Bearer #{JwtService.encode(user_id: jugador.id, rol: jugador.rol)}" } }

  describe "POST /api/v1/canchas" do
    let(:valid_params) do
      { nombre: "Cancha Panorámica 3", superficie: "cesped_sintetico", techada: true, precio_hora: 26_000.0 }
    end

    it "permite al admin crear una cancha (201 Created)" do
      post "/api/v1/canchas", params: valid_params, headers: admin_headers
      expect(response).to have_http_status(:created)
      expect(JSON.parse(response.body).dig("data", "precio_hora")).to eq(26_000.0)
    end

    it "deniega al jugador crear una cancha (403 Forbidden)" do
      post "/api/v1/canchas", params: valid_params, headers: jugador_headers
      expect(response).to have_http_status(:forbidden)
    end
  end
end