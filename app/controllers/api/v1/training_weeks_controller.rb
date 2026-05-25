module Api
  module V1
    class TrainingWeeksController < ApplicationController
      def index
        weeks = current_user.training_weeks.order(starts_on: :desc)
        render json: weeks.map { |week| TrainingWeekSerializer.new(week).as_json }
      end

      def show
        render json: TrainingWeekSerializer.new(current_user.training_weeks.find(params[:id]))
      end

      def create
        week = current_user.training_weeks.create!(week_params)
        render json: TrainingWeekSerializer.new(week), status: :created
      end

      private

      def week_params
        params.permit(:starts_on, :ends_on, :theme, :notes)
      end
    end
  end
end
