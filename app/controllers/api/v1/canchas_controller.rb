module Api
  module V1
    class CanchasController < ApplicationController
      before_action :authenticate_user!
      before_action :set_cancha, only: [:show, :update, :destroy, :disponibilidad]

      # GET /api/v1/canchas
      def index
        authorize Cancha
        canchas = policy_scope(Cancha).order(:id)
        render json: { data: canchas.map { |c| cancha_payload(c) } }, status: :ok
      end

      # GET /api/v1/canchas/:id
      def show
        authorize @cancha
        render json: { data: cancha_payload(@cancha) }, status: :ok
      end

      # GET /api/v1/canchas/:id/disponibilidad?fecha=2026-12-22
      def disponibilidad
        authorize @cancha, :show?
        fecha = params[:fecha].present? ? Date.iso8601(params[:fecha]) : Time.zone.today
        resultado = ::Canchas::DisponibilidadService.new(cancha: @cancha, fecha: fecha).call

        render json: { data: resultado }, status: :ok
      rescue Date::Error
        render json: { error: { code: "invalid_date", message: "Formato de fecha inválido (usar YYYY-MM-DD)" } },
               status: :unprocessable_entity
      end

      # POST /api/v1/canchas
      def create
        cancha = Cancha.new(cancha_params)
        authorize cancha

        cancha.save!
        render json: { data: cancha_payload(cancha) }, status: :created
      end

      # PATCH/PUT /api/v1/canchas/:id
      def update
        authorize @cancha
        @cancha.update!(cancha_params)
        render json: { data: cancha_payload(@cancha) }, status: :ok
      end

      # DELETE /api/v1/canchas/:id (baja lógica)
      def destroy
        authorize @cancha
        @cancha.update!(activa: false)
        head :no_content
      end

      private

      def set_cancha
        @cancha = Cancha.find(params[:id])
      end

      def cancha_params
        params.permit(:nombre, :superficie, :techada, :precio_hora, :activa)
      end

      def cancha_payload(cancha)
        {
          id: cancha.id,
          nombre: cancha.nombre,
          superficie: cancha.superficie,
          techada: cancha.techada,
          precio_hora: cancha.precio_hora.to_f,
          activa: cancha.activa
        }
      end
    end
  end
end