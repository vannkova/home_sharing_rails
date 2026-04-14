require "rails_helper"

RSpec.describe Booking do
  it "requires check_out after check_in" do
    b = build(:booking, check_in: Date.current, check_out: Date.current)
    expect(b).not_to be_valid
    expect(b.errors[:check_out]).to be_present
  end

  it "rejects guests above property max_guests" do
    p = create(:property, max_guests: 2)
    b = build(:booking, property: p, guests: 5)
    expect(b).not_to be_valid
    expect(b.errors[:guests]).to be_present
  end

  it "rejects overlap with an existing confirmed booking" do
    p = create(:property)
    create(:booking, property: p, status: :confirmed, check_in: "2026-05-01", check_out: "2026-05-05")
    overlap = build(:booking, property: p, status: :pending, check_in: "2026-05-03", check_out: "2026-05-07")
    expect(overlap).not_to be_valid
    expect(overlap.errors[:base]).to include(/overlap/i)
  end

  it "allows overlap with a declined booking" do
    p = create(:property)
    create(:booking, property: p, status: :declined, check_in: "2026-05-01", check_out: "2026-05-05")
    ok = build(:booking, property: p, status: :pending, check_in: "2026-05-03", check_out: "2026-05-07")
    expect(ok).to be_valid
  end
end
