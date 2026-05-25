require "rails_helper"

RSpec.describe "Event Tracking", type: :request do
  it "tracks daily loop product events" do
    user = create_user
    headers = auth_headers(user)

    post "/api/v1/daily_checkins", params: checkin_attributes, headers: headers
    post "/api/v1/recommendations/today", headers: headers

    recommendation_id = JSON.parse(response.body).dig("data", "id")

    post "/api/v1/recommendations/#{recommendation_id}/accept", headers: headers

    expect(EventLog.where(event_name: "checkin_created", actor: user)).to exist
    expect(EventLog.where(event_name: "recommendation_accepted", actor: user)).to exist
  end

  it "tracks auth failures without an actor" do
    post "/api/v1/auth/login", params: { email: "missing@example.com", password: "wrong" }

    event = EventLog.find_by(event_name: "login_failed")

    expect(response).to have_http_status(:unauthorized)
    expect(event).to be_present
    expect(event.metadata["email"]).to eq("missing@example.com")
  end

  def auth_headers(user)
    { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
  end

  def create_user
    user = User.create!(name: "Maria Runner", email: "maria#{SecureRandom.hex(4)}@example.com", password: "password123")
    user.create_athlete_profile!(
      primary_sport: "running",
      experience_level: "beginner",
      main_goal: "Build sustainable consistency",
      main_obstacle: "organization",
      available_days_per_week: 3
    )
    user
  end

  def checkin_attributes
    {
      energy_level: 2,
      sleep_quality: 4,
      fatigue_level: 2,
      muscle_soreness: 2,
      stress_level: 4,
      motivation_level: 3,
      available_minutes: 25,
      planned_training: "hard",
      training_completed: "not_yet",
      training_perception: "not_applicable"
    }
  end
end
