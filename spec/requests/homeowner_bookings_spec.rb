require "rails_helper"

RSpec.describe "Homeowner bookings", type: :request do
  let(:owner)    { create(:user, :homeowner) }
  let(:property) { create(:property, owner: owner) }
  let(:booking)  { create(:booking, property: property, status: :pending) }
  before { sign_in owner }

  it "confirms a pending booking" do
    patch confirm_homeowner_booking_path(booking)
    expect(booking.reload).to be_confirmed
  end

  it "declines a pending booking" do
    patch decline_homeowner_booking_path(booking)
    expect(booking.reload).to be_declined
  end
end
