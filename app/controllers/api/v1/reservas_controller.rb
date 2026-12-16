module Api
  module V1
    class ReservasController < ApplicationController
      include Pagy::Backend

      before_action :authenticate_user!
      before_action :set_reserva, only: [:show, :confirmar, :cancelar]

      # GET /api/v1/reservas?estado=confirmado&page=1&items=10
      def index
        authorize Reserva
        scope = policy_scope(Reserva)
                .includes(:cancha, :user)
                .por_estado(params[:estado])
                .desde(parse_datetime(params[:desde]))
                .hasta(parse_datetime(params[:hasta]))
                .order(inicio_at: :desc)

        pagy, reservas = pagy(scope, items: (params[:items] || 10).to_i.clamp(1, 50))

        render json: {
          data: ReservaSerializer.render_collection(reservas),
          meta: pagy_metadata(pagy)
        }, status: :ok
      end

      # GET /api/v1/reservas/:id
      def show
        authorize @reserva
        render json: { data: ReservaSerializer.render(@reserva) }, status: :ok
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

      # PATCH /api/v1/reservas/:id/confirmar
      def confirmar
        authorize @reserva, :confirmar?
        @reserva.confirmar!
        render json: { data: ReservaSerializer.render(@reserva) }, status: :ok
      rescue AASM::InvalidTransition => e
        render json: { error: { code: "invalid_transition", message: e.message } }, status: :unprocessable_entity
      end

      # PATCH /api/v1/reservas/:id/cancelar
      def cancelar
        authorize @reserva, :cancelar?
        @reserva.cancelar!
        render json: { data: ReservaSerializer.render(@reserva) }, status: :ok
      rescue AASM::InvalidTransition => e
        render json: { error: { code: "invalid_transition", message: e.message } }, status: :unprocessable_entity
      end

      private

      def set_reserva
        @reserva = Reserva.includes(:cancha, :user).find(params[:id])
      end

      def parse_datetime(raw_value)
        return nil if raw_value.blank?

        Time.zone.parse(raw_value.to_s)
      rescue ArgumentError
        nil
      end
    end
  end
end