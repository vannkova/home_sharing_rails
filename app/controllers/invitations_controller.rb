class InvitationsController < ApplicationController
  before_action :set_invitation

  def show
    unless user_signed_in?
      session[:invitation_token] = @invitation.token
      redirect_to new_user_registration_path and return
    end
    ensure_guest_role_for_current_user
  end

  def accept
    unless user_signed_in?
      session[:invitation_token] = @invitation.token
      redirect_to new_user_registration_path and return
    end
    ensure_guest_role_for_current_user

    check_in  = params[:check_in].presence  || @invitation.from_date
    check_out = params[:check_out].presence || @invitation.to_date
    guests    = params[:guests].presence    || 1

    booking = @invitation.property.bookings.build(
      guest: current_user,
      check_in: check_in,
      check_out: check_out,
      guests: guests.to_i,
      status: :confirmed,
      message: @invitation.message,
      waiver_accepted: true,
      invitation: @invitation
    )

    if booking.save
      @invitation.update!(status: :accepted, accepted_booking_id: booking.id)
      redirect_to guest_bookings_path, notice: "Invitation accepted — stay confirmed."
    else
      redirect_to invitation_path(@invitation.token), alert: booking.errors.full_messages.to_sentence
    end
  end

  private

  def set_invitation
    @invitation = Invitation.find_by!(token: params[:token])
    unless @invitation.pending?
      redirect_to root_path, alert: "This invitation is no longer valid." and return
    end
  end

  def ensure_guest_role_for_current_user
    return if current_user.guest?
    current_user.update!(guest: true)
  end
end
