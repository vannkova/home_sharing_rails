class ServiceContact < ApplicationRecord
  belongs_to :property
  validates :role, :name, :phone, presence: true
end
