module Api
  module V1
    module Admin
      class AthletesController < BaseController
        def index
          athletes = admin_athlete_scope.includes(:athlete_profile, :integration_accounts)
          athletes = athletes.where("name ILIKE :query OR email ILIKE :query", query: "%#{params[:q]}%") if params[:q].present?
          athletes = apply_status_filter(athletes)

          render json: {
            data: athletes.order(created_at: :desc).limit(limit).map { |athlete| AdminAthleteSerializer.new(athlete).as_json }
          }
        end

        def show
          athlete = admin_athlete_scope.find(params[:id])

          AuditLogger.log(
            "admin.athlete.viewed",
            actor: current_user,
            organization: current_organization,
            auditable: athlete,
            request: request
          )

          render json: {
            data: AdminAthleteSerializer.new(athlete).as_json.merge(
              athlete_profile: AthleteProfileSerializer.new(athlete.athlete_profile).as_json,
              recent_checkins: athlete.daily_checkins.order(checked_on: :desc).limit(14).map { |checkin| DailyCheckinSerializer.new(checkin).as_json },
              recent_recommendations: athlete.daily_recommendations.order(recommended_on: :desc).limit(14).map { |recommendation| DailyRecommendationSerializer.new(recommendation).as_json }
            )
          }
        end

        private

        def apply_status_filter(athletes)
          return athletes unless params[:status].present?

          active_ids = DailyCheckin.where(checked_on: (Date.current - 7.days)..Date.current).select(:user_id)

          case params[:status]
          when "active"
            athletes.where(id: active_ids)
          when "inactive"
            athletes.where.not(id: active_ids)
          else
            athletes
          end
        end

        def limit
          [[params.fetch(:limit, 50).to_i, 1].max, 100].min
        end
      end
    end
  end
end
