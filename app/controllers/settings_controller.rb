class SettingsController < ApplicationController
  layout "dashboard"
  before_action :authenticate_user!

  def show; end

  def update
    if current_user.update(settings_params)
      redirect_to settings_path, notice: "Settings updated."
    else
      render :show, status: :unprocessable_entity
    end
  end

  def switch_to_homeowner
    current_user.update!(homeowner: true)
    redirect_to homeowner_root_path, notice: "Switched to homeowner."
  end

  def switch_to_guest
    current_user.update!(guest: true)
    redirect_to guest_root_path, notice: "Switched to guest."
  end

  private

  def settings_params
    params.require(:user).permit(:name, :email, :homeowner, :guest)
  end
end
