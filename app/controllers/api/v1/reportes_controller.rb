module Api
  module V1
    class ReportesController < ApplicationController
      before_action :authenticate_user!

      # GET /api/v1/reportes/facturacion?anio=2026&mes=12&formato=json|csv|pdf
      def facturacion
        raise Pundit::NotAuthorizedError unless current_user.admin?

        anio = (params[:anio] || Time.zone.today.year).to_i
        mes = (params[:mes] || Time.zone.today.month).to_i

        unless (1..12).include?(mes) && anio.between?(2020, 2100)
          return render json: { error: { code: "invalid_period", message: "Parámetros anio o mes inválidos" } },
                        status: :unprocessable_entity
        end

        datos = ::Reportes::FacturacionMensualService.new(anio: anio, mes: mes).call
        formato = params[:formato].to_s.downcase

        case formato
        when "csv"
          csv_content = ::Reportes::ExportadorCsvService.new(datos).call
          send_data csv_content,
                    filename: "facturacion_#{datos[:periodo]}.csv",
                    type: "text/csv; charset=utf-8",
                    disposition: "attachment"
        when "pdf"
          pdf_content = ::Reportes::ExportadorPdfService.new(datos).call
          send_data pdf_content,
                    filename: "facturacion_#{datos[:periodo]}.pdf",
                    type: "application/pdf",
                    disposition: "attachment"
        else
          render json: { data: datos }, status: :ok
        end
      end
    end
  end
end