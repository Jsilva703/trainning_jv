module DailyLoop
  class TodayContextBuilder
    def initialize(user:, date: Date.current)
      @user = user
      @date = date
    end

    def call
      checkin = @user.daily_checkins.find_by(checked_on: @date)
      recommendation = @user.daily_recommendations.find_by(recommended_on: @date)
      score = ConsistencyScoreCalculator.new(user: @user, date: @date).call

      {
        date: @date,
        has_checked_in_today: checkin.present?,
        checkin: checkin,
        recommendation: recommendation,
        consistency_score: score
      }
    end
  end
end
