module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_user!, only: %i[register login]

      def register
        user = nil

        ActiveRecord::Base.transaction do
          user = User.create!(user_params)
          user.create_athlete_profile!(default_profile_params)
        end

        render json: auth_payload(user), status: :created
      end

      def login
        user = User.find_by(email: params[:email].to_s.downcase)

        if user&.authenticate(params[:password])
          EventTracker.track("login_succeeded", actor: user)
          render json: auth_payload(user)
        else
          EventTracker.track("login_failed", metadata: { email: params[:email].to_s.downcase })
          render_error("invalid_credentials", "Invalid email or password", :unauthorized)
        end
      end

      def me
        render json: {
          user: UserSerializer.new(current_user),
          athlete_profile: AthleteProfileSerializer.new(current_user.athlete_profile)
        }
      end

      private

      def auth_payload(user)
        {
          token: JsonWebToken.encode(user_id: user.id),
          user: UserSerializer.new(user),
          athlete_profile: AthleteProfileSerializer.new(user.athlete_profile)
        }
      end

      def user_params
        params.permit(:name, :email, :password)
      end

      def default_profile_params
        params.fetch(:athlete_profile, {}).permit(
          :primary_sport,
          :experience_level,
          :main_goal,
          :main_obstacle,
          :available_days_per_week,
          preferred_training_windows: []
        ).reverse_merge(
          primary_sport: "running",
          experience_level: "beginner",
          main_goal: "Build sustainable consistency",
          main_obstacle: "organization",
          available_days_per_week: 3,
          preferred_training_windows: []
        )
      end
    end
  end
end
