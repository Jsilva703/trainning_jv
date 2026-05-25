module Api
  module V1
    class ConsistencyScoresController < ApplicationController
      def current_week
        score = DailyLoop::ConsistencyScoreCalculator.new(user: current_user).call

        render json: { data: ConsistencyScoreSerializer.new(score).as_json }
      end
    end
  end
end
