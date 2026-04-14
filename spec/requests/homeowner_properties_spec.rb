require "rails_helper"

RSpec.describe "Homeowner properties", type: :request do
  let(:user) { create(:user, :homeowner) }
  before { sign_in user }

  it "creates a property with arrays from comma-separated strings" do
    post homeowner_properties_path, params: {
      property: {
        name: "Lake Place", location: "Tahoe", property_type: "Cabin",
        beds: 2, baths: 1, max_guests: 4,
        amenities_string: "WiFi, Fireplace", house_rules_string: "No pets",
        departure_instructions_string: "Lock up"
      }
    }
    expect(response).to redirect_to(homeowner_property_path(Property.last))
    expect(Property.last.amenities).to eq(%w[WiFi Fireplace])
  end
end
