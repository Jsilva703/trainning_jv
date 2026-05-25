require "rails_helper"

RSpec.describe "Admin Platform", type: :request do
  it "allows a global admin to see operational metrics across tenants" do
    admin = create_user(email: "admin@example.com", role: "admin")
    athlete = create_user(email: "athlete@example.com")
    athlete.daily_checkins.create!(checkin_attributes(checked_on: Date.current))
    athlete.integration_accounts.create!(
      provider: "strava",
      external_uid: "strava-123",
      connected_at: Time.current,
      sync_status: "synced"
    )

    get "/api/v1/admin/dashboard", headers: auth_headers(admin)

    body = JSON.parse(response.body)

    expect(response).to have_http_status(:ok)
    expect(body.dig("data", "athletes_active")).to eq(1)
    expect(body.dig("data", "checkins_today")).to eq(1)
    expect(body.dig("data", "strava_connected_accounts")).to eq(1)
    expect(AuditLog.where(action: "admin.dashboard.viewed", actor: admin)).to exist
  end

  it "keeps organization coaches scoped to their own athletes" do
    organization_a = Organization.create!(name: "Consultoria A", slug: "consultoria-a")
    organization_b = Organization.create!(name: "Consultoria B", slug: "consultoria-b")
    coach = create_user(email: "coach@example.com", role: "coach")
    athlete_a = create_user(email: "athlete-a@example.com")
    athlete_b = create_user(email: "athlete-b@example.com")

    organization_a.organization_memberships.create!(user: coach, role: "coach")
    organization_a.organization_memberships.create!(user: athlete_a, role: "athlete")
    organization_b.organization_memberships.create!(user: athlete_b, role: "athlete")

    get "/api/v1/admin/athletes", params: { organization_id: organization_a.id }, headers: auth_headers(coach)

    body = JSON.parse(response.body)

    expect(response).to have_http_status(:ok)
    expect(body["data"].map { |athlete| athlete["id"] }).to contain_exactly(athlete_a.id)

    get "/api/v1/admin/athletes/#{athlete_b.id}", params: { organization_id: organization_a.id }, headers: auth_headers(coach)

    expect(response).to have_http_status(:not_found)
  end

  it "blocks regular athletes from the admin platform" do
    athlete = create_user(email: "regular-athlete@example.com")

    get "/api/v1/admin/dashboard", headers: auth_headers(athlete)

    body = JSON.parse(response.body)

    expect(response).to have_http_status(:forbidden)
    expect(body.dig("error", "code")).to eq("forbidden")
  end

  it "requires organization context for non-global staff" do
    organization = Organization.create!(name: "Run Crew", slug: "run-crew")
    coach = create_user(email: "coach-no-context@example.com", role: "coach")
    organization.organization_memberships.create!(user: coach, role: "coach")

    get "/api/v1/admin/athletes", headers: auth_headers(coach)

    expect(response).to have_http_status(:forbidden)
  end

  def auth_headers(user)
    { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
  end

  def create_user(email:, role: "athlete")
    user = User.create!(name: email.split("@").first.titleize, email: email, password: "password123", role: role)
    user.create_athlete_profile!(
      primary_sport: "running",
      experience_level: "beginner",
      main_goal: "Build sustainable consistency",
      main_obstacle: "organization",
      available_days_per_week: 3
    )
    user
  end

  def checkin_attributes(checked_on:)
    {
      checked_on: checked_on,
      energy_level: 4,
      sleep_quality: 4,
      fatigue_level: 2,
      muscle_soreness: 2,
      stress_level: 2,
      motivation_level: 4,
      planned_training: "easy",
      training_completed: "completed_as_planned"
    }
  end
end
