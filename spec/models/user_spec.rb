require "rails_helper"

RSpec.describe User do
  it "requires at least one role" do
    u = build(:user, homeowner: false, guest: false)
    expect(u).not_to be_valid
    expect(u.errors[:base]).to include(/at least one role/i)
  end

  it "accepts both roles at once" do
    u = build(:user, homeowner: true, guest: true)
    expect(u).to be_valid
  end

  it "derives avatar initials from name" do
    u = create(:user, name: "Sarah Mitchell", guest: true)
    expect(u.avatar).to eq("SM")
  end
end
