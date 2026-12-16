class ApplicationController < ActionController::API
  include Pundit::Authorization

  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity
  rescue_from ActionController::ParameterMissing, with: :render_bad_request
  rescue_from Pundit::NotAuthorizedError, with: :render_forbidden

  attr_reader :current_user

  private

  def authenticate_user!
    header = request.headers["Authorization"]
    token = header.split(" ").last if header&.start_with?("Bearer ")
    payload = JwtService.decode(token) if token.present?

    @current_user = User.find_by(id: payload[:user_id]) if payload
    render_unauthorized unless @current_user
  end

  def render_unauthorized(message = "Token inválido o ausente")
    render json: { error: { code: "unauthorized", message: message } }, status: :unauthorized
  end

  def render_forbidden
    render json: { error: { code: "forbidden", message: "No tenés permisos para realizar esta acción" } }, status: :forbidden
  end

  def render_not_found(exception)
    render json: { error: { code: "not_found", message: exception.message } }, status: :not_found
  end

  def render_unprocessable_entity(exception)
    render json: {
      error: {
        code: "validation_error",
        message: "Los datos enviados no son válidos",
        details: exception.record.errors.full_messages
      }
    }, status: :unprocessable_entity
  end

  def render_bad_request(exception)
    render json: { error: { code: "bad_request", message: exception.message } }, status: :bad_request
  end
end