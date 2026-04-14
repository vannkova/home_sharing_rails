class Property < ApplicationRecord
  belongs_to :owner, class_name: "User"
  has_many :service_contacts, dependent: :destroy
  has_many :bookings, dependent: :destroy
  has_many :invitations, dependent: :destroy
  accepts_nested_attributes_for :service_contacts, allow_destroy: true

  validates :name, :location, :property_type, presence: true
  validates :beds, :baths, :max_guests, numericality: { greater_than: 0 }

  def guest_count
    bookings.where(status: %i[confirmed pending]).sum(:guests)
  end

  def upcoming_stays
    bookings.where(status: :confirmed).where("check_in >= ?", Date.current).count
  end
end
