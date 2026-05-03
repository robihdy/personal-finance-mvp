class ApplicationController < ActionController::Base
  include Pundit::Authorization

  allow_browser versions: :modern

  rescue_from Pundit::NotAuthorizedError, with: :pundit_not_authorized

  private

  def pundit_not_authorized
    flash[:alert] = t("errors.not_authorized")
    redirect_back_or_to root_path
  end
end
