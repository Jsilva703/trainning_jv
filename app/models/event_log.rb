class EventLog < ApplicationRecord
  belongs_to :actor, class_name: "User", optional: true
  belongs_to :organization, optional: true

  validates :event_name, :occurred_at, presence: true
end
