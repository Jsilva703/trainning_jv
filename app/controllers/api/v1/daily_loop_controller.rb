module Api
  module V1
    class DailyLoopController < ApplicationController
      def today
        context = DailyLoop::TodayContextBuilder.new(user: current_user).call

        render json: { data: DailyLoopSerializer.new(context).as_json }
      end
    end
  end
end
