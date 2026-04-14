class RegistrationsController < Devise::RegistrationsController
  protected

  def sign_up_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :homeowner, :guest)
  end

  def account_update_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :current_password, :homeowner, :guest)
  end

  def after_sign_up_path_for(resource)
    if (token = session.delete(:invitation_token))
      invitation_path(token: token)
    else
      resource.homeowner? ? homeowner_root_path : guest_root_path
    end
  end
end
