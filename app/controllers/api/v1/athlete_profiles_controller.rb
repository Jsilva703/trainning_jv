module Api
  module V1
    class AthleteProfilesController < ApplicationController
      def show
        render json: AthleteProfileSerializer.new(current_user.athlete_profile)
      end

      def update
        current_user.athlete_profile.update!(profile_params)
        EventTracker.track("onboarding_completed", actor: current_user) if onboarding_completed?

        render json: AthleteProfileSerializer.new(current_user.athlete_profile)
      end

      private

      def profile_params
        params.permit(
          :primary_sport,
          :experience_level,
          :main_goal,
          :main_obstacle,
          :available_days_per_week,
          :work_schedule,
          :typical_sleep_hours,
          preferred_training_windows: []
        )
      end

      def onboarding_completed?
        profile = current_user.athlete_profile

        profile.primary_sport.present? &&
          profile.experience_level.present? &&
          profile.main_goal.present? &&
          profile.main_obstacle.present?
      end
    end
  end
end
