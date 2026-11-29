class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception

  helper_method :gm_or_admin?

  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  def gm_or_admin?(galaxy)
    current_user.present? &&
      (current_user == galaxy.gm || current_user.authority == "admin")
  end

  def require_gm!(galaxy, message = "Only the GM can do that.")
    return if gm_or_admin?(galaxy)
    redirect_to galaxy_path(galaxy), alert: message
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:username])
  end
end