class SessionsController < Devise::SessionsController
  def after_sign_in_path_for(resource)
    if (token = session.delete(:invitation_token))
      invitation_path(token: token)
    else
      super
    end
  end
end
