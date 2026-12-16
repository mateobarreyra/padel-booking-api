module Reportes
  class FacturacionMensualService
    def initialize(anio:, mes:)
      @anio = anio.to_i
      @mes = mes.to_i
    end

    def call
      inicio_mes = Time.zone.local(@anio, @mes, 1).beginning_of_month
      fin_mes = inicio_mes.end_of_month

      reservas = Reserva.includes(:cancha, :user)
                        .where(estado: "confirmado", inicio_at: inicio_mes..fin_mes)
                        .order(:inicio_at)

      total_bruto = BigDecimal(reservas.sum(:monto_total).to_s).round(2)
      total_iva = BigDecimal(reservas.sum(:iva).to_s).round(2)
      total_neto = (total_bruto - total_iva).round(2)

      por_cancha = reservas.group_by(&:cancha).map do |cancha, lista|
        bruto_cancha = lista.sum(BigDecimal("0"), &:monto_total).round(2)
        iva_cancha = lista.sum(BigDecimal("0"), &:iva).round(2)
        {
          cancha_id: cancha.id,
          cancha_nombre: cancha.nombre,
          cantidad_turnos: lista.size,
          total_neto: (bruto_cancha - iva_cancha).round(2).to_f,
          total_iva: iva_cancha.to_f,
          total_bruto: bruto_cancha.to_f
        }
      end

      {
        periodo: format("%04d-%02d", @anio, @mes),
        cantidad_reservas_confirmadas: reservas.size,
        totales: {
          neto: total_neto.to_f,
          iva_21: total_iva.to_f,
          bruto: total_bruto.to_f
        },
        desglose_por_cancha: por_cancha,
        detalle: reservas.map do |r|
          {
            reserva_id: r.id,
            fecha: r.inicio_at.strftime("%Y-%m-%d %H:%M"),
            cancha: r.cancha.nombre,
            jugador: r.user.nombre,
            neto: (r.monto_total - r.iva).round(2).to_f,
            iva: r.iva.to_f,
            monto_total: r.monto_total.to_f
          }
        end
      }
    end
  end
end