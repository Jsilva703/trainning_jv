module Api
  module V1
    class PlannedSessionsController < ApplicationController
      def create
        week = current_user.training_weeks.find(params[:training_week_id])
        session = week.planned_sessions.create!(session_params)

        render json: PlannedSessionSerializer.new(session), status: :created
      end

      def update
        session = current_user.planned_sessions.find(params[:id])
        session.update!(session_params)

        render json: PlannedSessionSerializer.new(session)
      end

      private

      def session_params
        params.permit(
          :scheduled_on,
          :sport,
          :title,
          :description,
          :duration_minutes,
          :intensity,
          :status,
          :adjustment_reason
        )
      end
    end
  end
end
