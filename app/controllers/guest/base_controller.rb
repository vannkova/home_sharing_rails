class Guest::BaseController < ApplicationController
  layout "dashboard"
  before_action :authenticate_user!
  before_action :require_guest

  private

  def require_guest
    redirect_to root_path, alert: "Guest access only." unless current_user.guest?
  end
end
