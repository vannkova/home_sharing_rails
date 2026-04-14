require "rails_helper"

RSpec.describe "Invitations", type: :request do
  let(:owner)      { create(:user, :homeowner) }
  let(:property)   { create(:property, owner: owner, max_guests: 4) }
  let(:invitation) { create(:invitation, property: property, inviter: owner, from_date: "2027-02-01", to_date: "2027-02-05") }

  context "when not signed in" do
    it "saves token and redirects to signup" do
      get invitation_path(invitation.token)
      expect(response).to redirect_to(new_user_registration_path)
      expect(session[:invitation_token]).to eq(invitation.token)
    end
  end

  context "when signed in as a guest" do
    let(:guest) { create(:user) }
    before { sign_in guest }

    it "accepts and creates a confirmed booking" do
      post accept_invitation_path(invitation.token),
           params: { check_in: "2027-02-01", check_out: "2027-02-05", guests: 2 }
      booking = Booking.last
      expect(booking.status).to eq("confirmed")
      expect(booking.invitation).to eq(invitation)
      expect(invitation.reload).to be_accepted
    end
  end
end
