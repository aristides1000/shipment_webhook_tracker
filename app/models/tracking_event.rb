# frozen_string_literal: true

class TrackingEvent < ApplicationRecord
  belongs_to :shipment

  validates :external_event_id, presence: true, uniqueness: true
  validates :status, :occurred_at, presence: true

  before_update { raise ActiveRecord::ReadOnlyRecord, 'Tracking events are immutable' }
end
