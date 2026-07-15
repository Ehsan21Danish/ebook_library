class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActionController::ParameterMissing, with: :render_bad_request

  private

  def render_not_found(exception)
    render json: { error: "not_found", message: exception.message }, status: :not_found
  end

  def render_bad_request(exception)
    render json: { error: "bad_request", message: exception.message }, status: :bad_request
  end
end
