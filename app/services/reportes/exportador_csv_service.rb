require "csv"

module Reportes
  class ExportadorCsvService
    def initialize(reporte_data)
      @data = reporte_data
    end

    def call
      CSV.generate(headers: true) do |csv|
        csv << ["Reserva ID", "Fecha", "Cancha", "Jugador", "Neto ($)", "IVA 21% ($)", "Total Bruto ($)"]

        @data[:detalle].each do |fila|
          csv << [
            fila[:reserva_id],
            fila[:fecha],
            fila[:cancha],
            fila[:jugador],
            format("%.2f", fila[:neto]),
            format("%.2f", fila[:iva]),
            format("%.2f", fila[:monto_total])
          ]
        end

        csv << []
        csv << [
          "TOTAL PERIODO #{@data[:periodo]}",
          "",
          "",
          "#{@data[:cantidad_reservas_confirmadas]} turnos",
          format("%.2f", @data.dig(:totales, :neto)),
          format("%.2f", @data.dig(:totales, :iva_21)),
          format("%.2f", @data.dig(:totales, :bruto))
        ]
      end
    end
  end
end