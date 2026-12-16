module Api
  module V1
    class DocsController < ApplicationController
      # GET /api/v1/docs
      def openapi
        spec_path = Rails.root.join("public", "openapi.yaml")
        send_file spec_path, type: "application/yaml", disposition: "inline"
      end
    end
  end
end