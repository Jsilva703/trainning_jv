require "rails_helper"

RSpec.describe DailyLoop::RecommendationEngine do
  it "recommends rest for severe recovery risk" do
    user = create_user
    checkin = user.daily_checkins.create!(
      checked_on: Date.current,
      energy_level: 1,
      sleep_quality: 1,
      fatigue_level: 5,
      muscle_soreness: 4,
      stress_level: 4,
      motivation_level: 2,
      available_minutes: 60,
      planned_training: "hard"
    )

    recommendation = described_class.new(user: user, checkin: checkin).call

    expect(recommendation).to be_recommended_action_rest
    expect(recommendation.risk_level).to eq("high")
    expect(recommendation.fatigue_score).to be >= 65
  end

  it "recommends keeping the plan when recovery is good" do
    user = create_user
    checkin = user.daily_checkins.create!(
      checked_on: Date.current,
      energy_level: 5,
      sleep_quality: 5,
      fatigue_level: 1,
      muscle_soreness: 1,
      stress_level: 1,
      motivation_level: 5,
      available_minutes: 50,
      planned_training: "easy"
    )

    recommendation = described_class.new(user: user, checkin: checkin).call

    expect(recommendation).to be_recommended_action_keep_plan
    expect(recommendation.risk_level).to eq("low")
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
