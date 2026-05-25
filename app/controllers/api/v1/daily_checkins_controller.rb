module Api
  module V1
    class DailyCheckinsController < ApplicationController
      def create
        checkin = current_user.daily_checkins.find_or_initialize_by(checked_on: checkin_params[:checked_on] || Date.current)
        was_persisted = checkin.persisted?
        checkin.update!(checkin_params.except(:checked_on))
        EventTracker.track("checkin_created", actor: current_user, metadata: { checked_on: checkin.checked_on }) unless was_persisted

        render json: { data: DailyCheckinSerializer.new(checkin).as_json }, status: was_persisted ? :ok : :created
      end

      def today
        checkin = current_user.daily_checkins.find_by(checked_on: Date.current)

        if checkin
          render json: { data: DailyCheckinSerializer.new(checkin).as_json }
        else
          render_error("daily_checkin_not_found", "Daily check-in not found", :not_found)
        end
      end

      private

      def checkin_params
        params.permit(
          :checked_on,
          :energy_level,
          :sleep_quality,
          :fatigue_level,
          :stress_level,
          :muscle_soreness,
          :motivation_level,
          :available_minutes,
          :planned_training,
          :training_completed,
          :training_perception,
          :perceived_effort,
          :mood,
          :notes
        )
      end
    end
  end
end
