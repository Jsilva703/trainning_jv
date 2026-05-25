class IntegrationAccount < ApplicationRecord
  belongs_to :user

  enum :provider, { strava: "strava", garmin: "garmin", apple_health: "apple_health" }
  enum :sync_status, { idle: "idle", syncing: "syncing", failed: "failed", synced: "synced" }, prefix: true

  validates :provider, :external_uid, :connected_at, presence: true
  validates :provider, uniqueness: { scope: :user_id }
end
