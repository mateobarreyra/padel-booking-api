module Api
  module V1
    class ReservasController < ApplicationController
      before_action :authenticate_user!

      # GET /api/v1/reservas
      def index
        authorize Reserva
        reservas = policy_scope(Reserva).includes(:cancha, :user).order(inicio_at: :desc)
        render json: { data: ReservaSerializer.render_collection(reservas) }, status: :ok
      end

      # GET /api/v1/reservas/:id
      def show
        reserva = Reserva.includes(:cancha, :user).find(params[:id])
        authorize reserva
        render json: { data: ReservaSerializer.render(reserva) }, status: :ok
      end

      # POST /api/v1/reservas
      def create
        authorize Reserva

        inicio_at = parse_datetime(params.require(:inicio_at))
        resultado = Reservas::CrearReservaService.new(
          user: current_user,
          cancha_id: params.require(:cancha_id),
          inicio_at: inicio_at,
          duracion_horas: params[:duracion_horas] || 1,
          idempotency_key: request.headers["Idempotency-Key"]
        ).call

        if resultado.success?
          render json: { data: ReservaSerializer.render(resultado.reserva) }, status: resultado.status
        else
          render json: { error: { code: resultado.code, message: resultado.error } }, status: resultado.status
        end
      end

      private

      def parse_datetime(raw_value)
        Time.zone.parse(raw_value.to_s)
      rescue ArgumentError
        nil
      end
    end
  end
end