class Homeowner::InvitationsController < Homeowner::BaseController
  before_action :set_property, only: [:new, :create]

  def new
    @invitation = @property.invitations.build(
      from_date: Date.current + 14, to_date: Date.current + 17
    )
  end

  def create
    @invitation = @property.invitations.build(invitation_params.merge(inviter: current_user))
    if @invitation.save
      render :create
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    invitation = current_user.issued_invitations.find(params[:id])
    invitation.revoked! if invitation.pending?
    redirect_to homeowner_property_path(invitation.property), notice: "Invitation revoked."
  end

  private

  def set_property
    @property = current_user.owned_properties.find(params[:property_id])
  end

  def invitation_params
    params.require(:invitation).permit(:guest_email, :guest_name, :message, :from_date, :to_date)
  end
end
