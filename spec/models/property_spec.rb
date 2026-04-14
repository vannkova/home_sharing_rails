require "rails_helper"

RSpec.describe Property do
  it "is valid with default factory" do
    expect(build(:property)).to be_valid
  end

  it "stores amenities as an array" do
    p = create(:property, amenities: %w[Pool Gym])
    expect(p.reload.amenities).to eq(%w[Pool Gym])
  end
end
