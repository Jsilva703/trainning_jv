# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2026_05_25_000400) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "athlete_profiles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "primary_sport", null: false
    t.string "experience_level", null: false
    t.string "main_goal", null: false
    t.string "main_obstacle", null: false
    t.integer "available_days_per_week", default: 3, null: false
    t.jsonb "preferred_training_windows", default: [], null: false
    t.jsonb "work_schedule", default: {}, null: false
    t.decimal "typical_sleep_hours", precision: 3, scale: 1
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_athlete_profiles_on_user_id", unique: true
  end

  create_table "audit_logs", force: :cascade do |t|
    t.bigint "actor_id"
    t.bigint "organization_id"
    t.string "auditable_type"
    t.bigint "auditable_id"
    t.string "action", null: false
    t.jsonb "metadata", default: {}, null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "occurred_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["action", "occurred_at"], name: "index_audit_logs_on_action_and_occurred_at"
    t.index ["actor_id"], name: "index_audit_logs_on_actor_id"
    t.index ["auditable_type", "auditable_id"], name: "index_audit_logs_on_auditable"
    t.index ["occurred_at"], name: "index_audit_logs_on_occurred_at"
    t.index ["organization_id"], name: "index_audit_logs_on_organization_id"
  end

  create_table "community_posts", force: :cascade do |t|
    t.bigint "group_id", null: false
    t.bigint "user_id", null: false
    t.string "kind", default: "checkin", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["group_id", "created_at"], name: "index_community_posts_on_group_id_and_created_at"
    t.index ["group_id"], name: "index_community_posts_on_group_id"
    t.index ["user_id"], name: "index_community_posts_on_user_id"
  end

  create_table "daily_checkins", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.date "checked_on", null: false
    t.integer "energy_level", null: false
    t.integer "sleep_quality", null: false
    t.integer "stress_level", null: false
    t.integer "muscle_soreness", null: false
    t.integer "available_minutes"
    t.string "mood"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "fatigue_level", default: 3, null: false
    t.integer "motivation_level", default: 3, null: false
    t.string "planned_training", default: "none", null: false
    t.string "training_completed", default: "not_yet", null: false
    t.string "training_perception", default: "not_applicable", null: false
    t.integer "perceived_effort"
    t.index ["user_id", "checked_on"], name: "index_daily_checkins_on_user_id_and_checked_on", unique: true
    t.index ["user_id"], name: "index_daily_checkins_on_user_id"
  end

  create_table "daily_recommendations", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "daily_checkin_id", null: false
    t.bigint "planned_session_id"
    t.date "recommended_on", null: false
    t.string "recommended_action", null: false
    t.integer "fatigue_score", null: false
    t.string "risk_level", null: false
    t.string "consistency_context", default: "steady", null: false
    t.string "title", null: false
    t.text "message", null: false
    t.text "reason", null: false
    t.integer "suggested_duration_minutes"
    t.string "suggested_intensity", default: "easy", null: false
    t.datetime "generated_at", null: false
    t.datetime "accepted_at"
    t.datetime "dismissed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["daily_checkin_id"], name: "index_daily_recommendations_on_daily_checkin_id"
    t.index ["planned_session_id"], name: "index_daily_recommendations_on_planned_session_id"
    t.index ["user_id", "recommended_on"], name: "index_daily_recommendations_on_user_id_and_recommended_on", unique: true
    t.index ["user_id"], name: "index_daily_recommendations_on_user_id"
  end

  create_table "event_logs", force: :cascade do |t|
    t.string "event_name", null: false
    t.bigint "actor_id"
    t.bigint "organization_id"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "occurred_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["actor_id"], name: "index_event_logs_on_actor_id"
    t.index ["event_name", "occurred_at"], name: "index_event_logs_on_event_name_and_occurred_at"
    t.index ["occurred_at"], name: "index_event_logs_on_occurred_at"
    t.index ["organization_id"], name: "index_event_logs_on_organization_id"
  end

  create_table "group_memberships", force: :cascade do |t|
    t.bigint "group_id", null: false
    t.bigint "user_id", null: false
    t.string "role", default: "member", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["group_id", "user_id"], name: "index_group_memberships_on_group_id_and_user_id", unique: true
    t.index ["group_id"], name: "index_group_memberships_on_group_id"
    t.index ["user_id"], name: "index_group_memberships_on_user_id"
  end

  create_table "groups", force: :cascade do |t|
    t.bigint "organization_id"
    t.bigint "owner_id", null: false
    t.string "name", null: false
    t.text "description"
    t.string "focus", default: "consistency", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_groups_on_organization_id"
    t.index ["owner_id"], name: "index_groups_on_owner_id"
  end

  create_table "integration_accounts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "provider", null: false
    t.string "external_uid", null: false
    t.jsonb "scopes", default: [], null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "connected_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "encrypted_access_token"
    t.text "encrypted_refresh_token"
    t.datetime "token_expires_at"
    t.string "sync_status", default: "idle", null: false
    t.datetime "last_synced_at"
    t.text "last_sync_error"
    t.integer "webhook_failures_count", default: 0, null: false
    t.index ["provider", "external_uid"], name: "index_integration_accounts_on_provider_and_external_uid", unique: true
    t.index ["provider", "sync_status"], name: "index_integration_accounts_on_provider_and_sync_status"
    t.index ["token_expires_at"], name: "index_integration_accounts_on_token_expires_at"
    t.index ["user_id", "provider"], name: "index_integration_accounts_on_user_id_and_provider", unique: true
    t.index ["user_id"], name: "index_integration_accounts_on_user_id"
  end

  create_table "organization_memberships", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "user_id", null: false
    t.string "role", default: "athlete", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "role"], name: "index_organization_memberships_on_organization_id_and_role"
    t.index ["organization_id", "user_id"], name: "index_organization_memberships_on_organization_id_and_user_id", unique: true
    t.index ["organization_id"], name: "index_organization_memberships_on_organization_id"
    t.index ["user_id"], name: "index_organization_memberships_on_user_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "kind", default: "community", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "plan_type", default: "solo", null: false
    t.boolean "active", default: true, null: false
    t.index ["active"], name: "index_organizations_on_active"
    t.index ["plan_type"], name: "index_organizations_on_plan_type"
    t.index ["slug"], name: "index_organizations_on_slug", unique: true
  end

  create_table "planned_sessions", force: :cascade do |t|
    t.bigint "training_week_id", null: false
    t.date "scheduled_on", null: false
    t.string "sport", null: false
    t.string "title", null: false
    t.text "description"
    t.integer "duration_minutes", default: 0, null: false
    t.string "intensity", default: "easy", null: false
    t.string "status", default: "planned", null: false
    t.text "adjustment_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["training_week_id", "scheduled_on"], name: "index_planned_sessions_on_training_week_id_and_scheduled_on"
    t.index ["training_week_id"], name: "index_planned_sessions_on_training_week_id"
  end

  create_table "session_logs", force: :cascade do |t|
    t.bigint "planned_session_id", null: false
    t.bigint "user_id", null: false
    t.string "outcome", null: false
    t.integer "actual_duration_minutes"
    t.integer "perceived_effort"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["planned_session_id"], name: "index_session_logs_on_planned_session_id"
    t.index ["user_id"], name: "index_session_logs_on_user_id"
  end

  create_table "training_weeks", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.string "theme"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "starts_on"], name: "index_training_weeks_on_user_id_and_starts_on", unique: true
    t.index ["user_id"], name: "index_training_weeks_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "role", default: "athlete", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "athlete_profiles", "users"
  add_foreign_key "audit_logs", "organizations"
  add_foreign_key "audit_logs", "users", column: "actor_id"
  add_foreign_key "community_posts", "groups"
  add_foreign_key "community_posts", "users"
  add_foreign_key "daily_checkins", "users"
  add_foreign_key "daily_recommendations", "daily_checkins"
  add_foreign_key "daily_recommendations", "planned_sessions"
  add_foreign_key "daily_recommendations", "users"
  add_foreign_key "event_logs", "organizations"
  add_foreign_key "event_logs", "users", column: "actor_id"
  add_foreign_key "group_memberships", "groups"
  add_foreign_key "group_memberships", "users"
  add_foreign_key "groups", "organizations"
  add_foreign_key "groups", "users", column: "owner_id"
  add_foreign_key "integration_accounts", "users"
  add_foreign_key "organization_memberships", "organizations"
  add_foreign_key "organization_memberships", "users"
  add_foreign_key "planned_sessions", "training_weeks"
  add_foreign_key "session_logs", "planned_sessions"
  add_foreign_key "session_logs", "users"
  add_foreign_key "training_weeks", "users"
end
