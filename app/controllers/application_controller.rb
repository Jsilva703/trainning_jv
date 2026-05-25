class ApplicationController < ActionController::API
  before_action :authenticate_user!

  attr_reader :current_user

  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
  rescue_from ActionController::ParameterMissing, with: :bad_request

  private

  def authenticate_user!
    token = request.authorization.to_s.split.last
    payload = JsonWebToken.decode(token)
    @current_user = User.find_by(id: payload&.fetch("user_id", nil))

    render_error("unauthorized", "Unauthorized", :unauthorized) unless @current_user
  end

  def not_found
    render_error("not_found", "Not found", :not_found)
  end

  def unprocessable_entity(error)
    render_error("validation_error", "Validation failed", :unprocessable_entity, error.record.errors.full_messages)
  end

  def bad_request(error)
    render_error("bad_request", error.message, :bad_request)
  end

  def render_error(code, message, status, details = nil)
    payload = { error: { code: code, message: message } }
    payload[:error][:details] = details if details.present?

    render json: payload, status: status
  end
end
