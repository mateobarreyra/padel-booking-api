module Canchas
  class DisponibilidadService
    HORA_APERTURA = 8
    HORA_CIERRE = 23

    def initialize(cancha:, fecha:)
      @cancha = cancha
      @fecha = fecha
    end

    def call
      inicio_dia = @fecha.in_time_zone.change(hour: HORA_APERTURA, min: 0, sec: 0)
      fin_dia = @fecha.in_time_zone.change(hour: HORA_CIERRE, min: 0, sec: 0)

      reservas_activas = Reserva.where(cancha_id: @cancha.id, estado: %w[pendiente confirmado])
                                .where("inicio_at < ? AND fin_at > ?", fin_dia, inicio_dia)
                                .to_a

      slots = (HORA_APERTURA...HORA_CIERRE).map do |hora|
        slot_inicio = @fecha.in_time_zone.change(hour: hora, min: 0, sec: 0)
        slot_fin = slot_inicio + 1.hour
        ocupado = reservas_activas.any? { |r| r.inicio_at < slot_fin && r.fin_at > slot_inicio }

        {
          inicio_at: slot_inicio.iso8601,
          fin_at: slot_fin.iso8601,
          disponible: !ocupado
        }
      end

      {
        cancha_id: @cancha.id,
        cancha_nombre: @cancha.nombre,
        fecha: @fecha.to_date.iso8601,
        slots: slots
      }
    end
  end
end