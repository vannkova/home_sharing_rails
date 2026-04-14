class Homeowner::BaseController < ApplicationController
  layout "dashboard"
  before_action :authenticate_user!
  before_action :require_homeowner

  private

  def require_homeowner
    redirect_to root_path, alert: "Homeowner access only." unless current_user.homeowner?
  end
end
