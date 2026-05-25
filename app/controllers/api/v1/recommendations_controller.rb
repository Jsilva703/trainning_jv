module Api
  module V1
    class RecommendationsController < ApplicationController
      def today
        checkin = current_user.daily_checkins.find_by(checked_on: Date.current)
        return render_error("daily_checkin_required", "Daily check-in required before recommendation", :unprocessable_content) unless checkin

        recommendation = DailyLoop::RecommendationEngine.new(user: current_user, checkin: checkin).call

        render json: { data: DailyRecommendationSerializer.new(recommendation).as_json }, status: :created
      end

      def show_today
        recommendation = current_user.daily_recommendations.find_by(recommended_on: Date.current)
        return render_error("recommendation_not_found", "Daily recommendation not found", :not_found) unless recommendation

        render json: { data: DailyRecommendationSerializer.new(recommendation).as_json }
      end

      def accept
        recommendation = current_user.daily_recommendations.find(params[:id])
        recommendation.update!(accepted_at: Time.current, dismissed_at: nil)
        EventTracker.track(
          "recommendation_accepted",
          actor: current_user,
          metadata: { recommendation_id: recommendation.id, recommended_action: recommendation.recommended_action }
        )

        render json: { data: DailyRecommendationSerializer.new(recommendation).as_json }
      end

      def dismiss
        recommendation = current_user.daily_recommendations.find(params[:id])
        recommendation.update!(dismissed_at: Time.current, accepted_at: nil)

        render json: { data: DailyRecommendationSerializer.new(recommendation).as_json }
      end
    end
  end
end
