module Api
  module V1
    class AuthController < ApplicationController
      before_action :authenticate_user!, only: [:me]

      # POST /api/v1/auth/register
      def register
        user = User.new(register_params)
        user.rol = "jugador" # Siempre se registra como jugador por seguridad

        user.save!
        token = JwtService.encode({ user_id: user.id, rol: user.rol })

        render json: {
          token: token,
          user: user_payload(user)
        }, status: :created
      end

      # POST /api/v1/auth/login
      def login
        user = User.find_by(email: params.require(:email).to_s.downcase.strip)

        if user&.authenticate(params.require(:password))
          token = JwtService.encode({ user_id: user.id, rol: user.rol })
          render json: {
            token: token,
            user: user_payload(user)
          }, status: :ok
        else
          render_unauthorized("Credenciales inválidas")
        end
      end

      # GET /api/v1/auth/me
      def me
        render json: { user: user_payload(current_user) }, status: :ok
      end

      private

      def register_params
        params.permit(:nombre, :email, :password, :password_confirmation)
      end

      def user_payload(user)
        {
          id: user.id,
          nombre: user.nombre,
          email: user.email,
          rol: user.rol
        }
      end
    end
  end
end