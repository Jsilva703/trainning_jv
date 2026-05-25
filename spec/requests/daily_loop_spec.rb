require "rails_helper"

RSpec.describe "Daily Consistency Loop", type: :request do
  it "creates today's check-in, generates recommendation, and returns the daily loop context" do
    user = create_user
    token = JsonWebToken.encode(user_id: user.id)
    headers = auth_headers(token)

    post "/api/v1/daily_checkins", params: {
      energy_level: 2,
      sleep_quality: 4,
      fatigue_level: 2,
      muscle_soreness: 2,
      stress_level: 4,
      motivation_level: 3,
      available_minutes: 25,
      planned_training: "hard",
      training_completed: "not_yet",
      training_perception: "not_applicable",
      mood: "tired",
      notes: "Workday was heavy."
    }, headers: headers

    checkin_body = JSON.parse(response.body)

    expect(response).to have_http_status(:created)
    expect(checkin_body.dig("data", "fatigue_score")).to be >= 50
    expect(checkin_body.dig("data", "planned_training")).to eq("hard")

    post "/api/v1/recommendations/today", headers: headers

    recommendation_body = JSON.parse(response.body)

    expect(response).to have_http_status(:created)
    expect(recommendation_body.dig("data", "recommended_action")).to eq("minimum_viable_workout")
    expect(recommendation_body.dig("data", "message")).to be_present

    get "/api/v1/daily_loop/today", headers: headers

    loop_body = JSON.parse(response.body)

    expect(response).to have_http_status(:ok)
    expect(loop_body.dig("data", "has_checked_in_today")).to eq(true)
    expect(loop_body.dig("data", "checkin", "mood")).to eq("tired")
    expect(loop_body.dig("data", "recommendation", "recommended_action")).to eq("minimum_viable_workout")
    expect(loop_body.dig("data", "consistency_score", "score")).to be_between(0, 100)
  end

  it "requires a check-in before generating a recommendation" do
    user = create_user

    post "/api/v1/recommendations/today", headers: auth_headers(JsonWebToken.encode(user_id: user.id))

    body = JSON.parse(response.body)

    expect(response).to have_http_status(:unprocessable_content)
    expect(body.dig("error", "code")).to eq("daily_checkin_required")
  end

  it "returns current week consistency score" do
    user = create_user
    token = JsonWebToken.encode(user_id: user.id)

    user.daily_checkins.create!(
      checked_on: Date.current,
      energy_level: 4,
      sleep_quality: 4,
      fatigue_level: 2,
      muscle_soreness: 2,
      stress_level: 2,
      motivation_level: 4,
      training_completed: "completed_adjusted",
      planned_training: "easy"
    )

    get "/api/v1/consistency_scores/current_week", headers: auth_headers(token)

    body = JSON.parse(response.body)

    expect(response).to have_http_status(:ok)
    expect(body.dig("data", "classification")).to be_present
    expect(body.dig("data", "checkin_adherence")).to be >= 0
    expect(body.dig("data", "message")).to be_present
  end

  def auth_headers(token)
    { "Authorization" => "Bearer #{token}" }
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
end
