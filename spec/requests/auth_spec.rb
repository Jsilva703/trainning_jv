require "rails_helper"

RSpec.describe "Authentication", type: :request do
  describe "POST /api/v1/auth/register" do
    it "creates an athlete user, profile, and token" do
      post "/api/v1/auth/register", params: {
        name: "Maria Runner",
        email: "Maria.Register.#{SecureRandom.hex(4)}@Example.com",
        password: "password123",
        athlete_profile: {
          primary_sport: "running",
          experience_level: "beginner",
          main_goal: "First 10K with consistency",
          main_obstacle: "work",
          available_days_per_week: 3,
          preferred_training_windows: ["morning", "evening"]
        }
      }

      body = JSON.parse(response.body)

      expect(response).to have_http_status(:created), response.body
      expect(body["token"]).to be_present
      expect(body.dig("user", "email")).to start_with("maria.register.")
      expect(body.dig("athlete_profile", "primary_sport")).to eq("running")
      expect(body.dig("athlete_profile", "main_obstacle")).to eq("work")
      expect(User.count).to eq(1)
      expect(AthleteProfile.count).to eq(1)
    end

    it "returns validation errors for duplicate email" do
      create_user(email: "maria@example.com")

      post "/api/v1/auth/register", params: {
        name: "Maria Runner",
        email: "maria@example.com",
        password: "password123"
      }

      body = JSON.parse(response.body)

      expect(response).to have_http_status(:unprocessable_content)
      expect(body.dig("error", "code")).to eq("validation_error")
      expect(body.dig("error", "details").join).to include("Email")
    end
  end

  describe "POST /api/v1/auth/login" do
    it "returns a token for valid credentials" do
      create_user(email: "maria@example.com", password: "password123")

      post "/api/v1/auth/login", params: {
        email: "maria@example.com",
        password: "password123"
      }

      body = JSON.parse(response.body)

      expect(response).to have_http_status(:ok)
      expect(body["token"]).to be_present
      expect(body.dig("user", "email")).to eq("maria@example.com")
    end

    it "rejects invalid credentials" do
      create_user(email: "maria@example.com", password: "password123")

      post "/api/v1/auth/login", params: {
        email: "maria@example.com",
        password: "wrong-password"
      }

      body = JSON.parse(response.body)

      expect(response).to have_http_status(:unauthorized)
      expect(body.dig("error", "code")).to eq("invalid_credentials")
    end
  end

  describe "GET /api/v1/auth/me" do
    it "returns the authenticated athlete context" do
      user = create_user(email: "maria@example.com")
      token = JsonWebToken.encode(user_id: user.id)

      get "/api/v1/auth/me", headers: { "Authorization" => "Bearer #{token}" }

      body = JSON.parse(response.body)

      expect(response).to have_http_status(:ok)
      expect(body.dig("user", "email")).to eq("maria@example.com")
      expect(body.dig("athlete_profile", "main_goal")).to eq("Build sustainable consistency")
    end

    it "rejects requests without token" do
      get "/api/v1/auth/me"

      body = JSON.parse(response.body)

      expect(response).to have_http_status(:unauthorized)
      expect(body.dig("error", "code")).to eq("unauthorized")
    end
  end

  def create_user(email:, password: "password123")
    user = User.create!(name: "Maria Runner", email: email, password: password)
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
