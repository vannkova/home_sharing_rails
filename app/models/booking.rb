class Booking < ApplicationRecord
  enum :status, { confirmed: 0, pending: 1, declined: 2, cancelled: 3 }

  belongs_to :property
  belongs_to :guest, class_name: "User"
  belongs_to :invitation, optional: true

  validates :check_in, :check_out, :guests, presence: true
  validate :check_out_after_check_in
  validate :respects_max_guests
  validate :no_overlap_with_confirmed

  private

  def check_out_after_check_in
    return if check_in.blank? || check_out.blank?
    errors.add(:check_out, "must be after check-in") if check_out <= check_in
  end

  def respects_max_guests
    return if property.blank? || guests.blank?
    errors.add(:guests, "exceeds property max (#{property.max_guests})") if guests > property.max_guests
  end

  def no_overlap_with_confirmed
    return if property.blank? || check_in.blank? || check_out.blank?
    scope = property.bookings.where(status: :confirmed).where.not(id: id)
    overlapping = scope.where("check_in < ? AND check_out > ?", check_out, check_in).exists?
    errors.add(:base, "Dates overlap with an existing confirmed booking") if overlapping
  end
end
