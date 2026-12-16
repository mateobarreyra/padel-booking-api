module Reservas
  class CrearReservaService
    Result = Struct.new(:success?, :reserva, :error, :code, :status, keyword_init: true)

    IVA_DIVISOR = BigDecimal("1.21")

    def initialize(user:, cancha_id:, inicio_at:, duracion_horas: 1, idempotency_key: nil)
      @user = user
      @cancha_id = cancha_id
      @inicio_at = inicio_at
      @duracion_horas = duracion_horas.to_i
      @idempotency_key = idempotency_key.presence
    end

    def call
      return failure("La duración mínima es de 1 hora", "invalid_duration", :unprocessable_entity) if @duracion_horas < 1
      return failure("Fecha de inicio inválida", "invalid_datetime", :unprocessable_entity) if @inicio_at.blank?

      if @idempotency_key
        existente = Reserva.find_by(idempotency_key: @idempotency_key)
        return Result.new(success?: true, reserva: existente, status: :ok) if existente
      end

      cancha = Cancha.find_by(id: @cancha_id, activa: true)
      return failure("Cancha no encontrada o inactiva", "not_found", :not_found) unless cancha

      fin_at = @inicio_at + @duracion_horas.hours

      # Bloqueo pesimista a nivel fila en PostgreSQL (SELECT ... FOR UPDATE)
      cancha.with_lock do
        if horario_superpuesto?(cancha.id, @inicio_at, fin_at)
          return failure("La cancha ya tiene una reserva activa en ese rango horario", "conflict", :conflict)
        end

        monto_total = (cancha.precio_hora * BigDecimal(@duracion_horas.to_s)).round(2)
        neto = (monto_total / IVA_DIVISOR).round(2)
        iva = (monto_total - neto).round(2)

        reserva = Reserva.create!(
          cancha: cancha,
          user: @user,
          inicio_at: @inicio_at,
          fin_at: fin_at,
          estado: "pendiente",
          monto_total: monto_total,
          iva: iva,
          idempotency_key: @idempotency_key
        )

        Result.new(success?: true, reserva: reserva, status: :created)
      end
    rescue ActiveRecord::RecordNotUnique
      if @idempotency_key && (existente = Reserva.find_by(idempotency_key: @idempotency_key))
        return Result.new(success?: true, reserva: existente, status: :ok)
      end

      failure("Conflicto de concurrencia al registrar la reserva", "conflict", :conflict)
    rescue ActiveRecord::RecordInvalid => e
      failure(e.record.errors.full_messages.join(", "), "validation_error", :unprocessable_entity)
    end

    private

    def horario_superpuesto?(cancha_id, inicio, fin)
      Reserva.where(cancha_id: cancha_id, estado: %w[pendiente confirmado])
             .where("inicio_at < ? AND fin_at > ?", fin, inicio)
             .exists?
    end

    def failure(message, code, status)
      Result.new(success?: false, error: message, code: code, status: status)
    end
  end
end