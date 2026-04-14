require "rails_helper"

RSpec.describe Invitation do
  it "auto-generates a URL-safe token" do
    inv = create(:invitation)
    expect(inv.token).to match(/\A[\w\-]{16,}\z/)
  end

  it "enforces token uniqueness" do
    inv1 = create(:invitation)
    inv2 = build(:invitation, token: inv1.token)
    expect(inv2).not_to be_valid
  end

  it "to_param returns the token" do
    inv = create(:invitation)
    expect(inv.to_param).to eq(inv.token)
  end
end
