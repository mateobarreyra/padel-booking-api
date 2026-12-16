require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  describe "POST /api/v1/auth/register" do
    it "registra un nuevo jugador y devuelve token JWT" do
      post "/api/v1/auth/register", params: {
        nombre: "Lucas Pérez",
        email: "lucas@padelapi.com",
        password: "Password123!",
        password_confirmation: "Password123!"
      }

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["token"]).to be_present
      expect(body.dig("user", "rol")).to eq("jugador")
    end
  end

  describe "POST /api/v1/auth/login y GET /api/v1/auth/me" do
    let!(:user) do
      User.create!(
        nombre: "Mateo Jugador",
        email: "mateo@padelapi.com",
        password: "Password123!",
        rol: "jugador"
      )
    end

    it "autentica credenciales válidas y permite consultar /me" do
      post "/api/v1/auth/login", params: { email: "mateo@padelapi.com", password: "Password123!" }
      expect(response).to have_http_status(:ok)

      token = JSON.parse(response.body)["token"]
      get "/api/v1/auth/me", headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).dig("user", "email")).to eq("mateo@padelapi.com")
    end

    it "rechaza acceso a /me sin token con 401" do
      get "/api/v1/auth/me"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end