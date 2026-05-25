module Api
  module V1
    class SessionLogsController < ApplicationController
      def create
        session = current_user.planned_sessions.find(params[:planned_session_id])
        log = session.session_logs.create!(log_params.merge(user: current_user))
        sync_session_status(session, log)

        render json: {
          session_log: log.as_json(except: %i[updated_at]),
          planned_session: PlannedSessionSerializer.new(session)
        }, status: :created
      end

      private

      def log_params
        params.permit(:outcome, :actual_duration_minutes, :perceived_effort, :notes)
      end

      def sync_session_status(session, log)
        status = case log.outcome
        when "completed", "adjusted_completed", "rest_taken"
          "completed"
        else
          "skipped"
        end

        session.update!(status: status)
      end
    end
  end
end
