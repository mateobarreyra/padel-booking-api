require "prawn"
require "prawn/table"

module Reportes
  class ExportadorPdfService
    def initialize(reporte_data)
      @data = reporte_data
    end

    def call
      Prawn::Document.new(page_size: "A4", margin: 40) do |pdf|
        pdf.text "PADEL BOOKING API - CIERRE FINANCIERO MENSUAL", size: 16, style: :bold
        pdf.text "Periodo: #{@data[:periodo]} | Generado: #{Time.zone.now.strftime('%Y-%m-%d %H:%M')}", size: 10, color: "555555"
        pdf.move_down 15

        resumen_rows = [
          ["Turnos Confirmados", "Total Neto ($)", "IVA 21% ($)", "Total Bruto ($)"],
          [
            @data[:cantidad_reservas_confirmadas].to_s,
            format("$ %.2f", @data.dig(:totales, :neto)),
            format("$ %.2f", @data.dig(:totales, :iva_21)),
            format("$ %.2f", @data.dig(:totales, :bruto))
          ]
        ]
        pdf.table(resumen_rows, header: true, width: pdf.bounds.width) do
          row(0).font_style = :bold
          row(0).background_color = "EEEEEE"
        end

        pdf.move_down 20
        pdf.text "Desglose por Cancha", size: 12, style: :bold
        pdf.move_down 8

        cancha_rows = [["Cancha", "Turnos", "Neto ($)", "IVA ($)", "Bruto ($)"]]
        @data[:desglose_por_cancha].each do |c|
          cancha_rows << [
            c[:cancha_nombre],
            c[:cantidad_turnos].to_s,
            format("$ %.2f", c[:total_neto]),
            format("$ %.2f", c[:total_iva]),
            format("$ %.2f", c[:total_bruto])
          ]
        end

        if cancha_rows.size > 1
          pdf.table(cancha_rows, header: true, width: pdf.bounds.width) do
            row(0).font_style = :bold
            row(0).background_color = "EEEEEE"
          end
        else
          pdf.text "No se registran reservas confirmadas en el periodo seleccionado.", size: 10
        end
      end.render
    end
  end
end