require "rails_helper"

RSpec.describe "Guest bookings", type: :request do
  let(:guest)    { create(:user) }                         # guest trait is default
  let(:owner)    { create(:user, :homeowner) }
  let(:property) { create(:property, owner: owner, max_guests: 4) }
  before { sign_in guest }

  it "creates a pending booking" do
    post guest_property_bookings_path(property), params: {
      booking: { check_in: "2027-01-01", check_out: "2027-01-05", guests: 2, message: "Hi", waiver_accepted: true }
    }
    expect(response).to redirect_to(guest_bookings_path)
    expect(property.bookings.last).to be_pending
  end
end
