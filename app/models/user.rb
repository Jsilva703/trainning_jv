class User < ApplicationRecord
  has_secure_password

  has_one :athlete_profile, dependent: :destroy
  has_many :daily_checkins, dependent: :destroy
  has_many :daily_recommendations, dependent: :destroy
  has_many :training_weeks, dependent: :destroy
  has_many :planned_sessions, through: :training_weeks
  has_many :session_logs, dependent: :destroy
  has_many :organization_memberships, dependent: :destroy
  has_many :organizations, through: :organization_memberships
  has_many :group_memberships, dependent: :destroy
  has_many :groups, through: :group_memberships
  has_many :community_posts, dependent: :destroy
  has_many :integration_accounts, dependent: :destroy
  has_many :event_logs, foreign_key: :actor_id, dependent: :nullify
  has_many :audit_logs, foreign_key: :actor_id, dependent: :nullify

  enum :role, { athlete: "athlete", coach: "coach", admin: "admin" }, default: "athlete"

  normalizes :email, with: ->(email) { email.to_s.strip.downcase }

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
end
