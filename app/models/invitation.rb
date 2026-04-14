class Invitation < ApplicationRecord
  enum :status, { pending: 0, accepted: 1, revoked: 2 }

  belongs_to :property
  belongs_to :inviter, class_name: "User"
  belongs_to :accepted_booking, class_name: "Booking", optional: true, foreign_key: :accepted_booking_id

  validates :guest_email, :from_date, :to_date, presence: true
  validates :token, presence: true, uniqueness: true
  validate  :to_after_from

  before_validation :ensure_token, on: :create

  def to_param = token

  private

  def ensure_token
    self.token ||= SecureRandom.urlsafe_base64(16)
  end

  def to_after_from
    return if from_date.blank? || to_date.blank?
    errors.add(:to_date, "must be after from-date") if to_date <= from_date
  end
end
