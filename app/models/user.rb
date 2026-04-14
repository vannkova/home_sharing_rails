class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :rememberable, :validatable

  has_many :owned_properties, class_name: "Property", foreign_key: :owner_id, dependent: :destroy
  has_many :bookings_as_guest, class_name: "Booking", foreign_key: :guest_id, dependent: :destroy
  has_many :issued_invitations, class_name: "Invitation", foreign_key: :inviter_id, dependent: :destroy

  validates :name, presence: true
  validate :must_have_at_least_one_role

  before_validation :derive_avatar, on: :create

  private

  def must_have_at_least_one_role
    return if homeowner? || guest?
    errors.add(:base, "Select at least one role (host, guest, or both)")
  end

  def derive_avatar
    return if avatar.present? || name.blank?
    self.avatar = name.split.first(2).map { |p| p[0] }.join.upcase
  end
end
