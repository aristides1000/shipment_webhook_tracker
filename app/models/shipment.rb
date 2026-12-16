# frozen_string_literal: true

class Shipment < ApplicationRecord
  ALLOWED_STATUSES = Set.new(%w[created picked_up in_transit out_for_delivery delivered exception]).freeze

  belongs_to :quote
  has_many :tracking_events, dependent: :destroy

  validates :carrier, :service_level, :tracking_number, :recipient_email, presence: true
  validates :tracking_number, uniqueness: true
  validates :price, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: ALLOWED_STATUSES }
end
