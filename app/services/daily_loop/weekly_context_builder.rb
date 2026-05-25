require "set"

module DailyLoop
  class WeeklyContextBuilder
    def initialize(user:, date: Date.current)
      @user = user
      @date = date
      @period_start = date.beginning_of_week
      @period_end = date.end_of_week
    end

    def call
      checkins = @user.daily_checkins.where(checked_on: @period_start..@date)
      recent_checkins = @user.daily_checkins.where(checked_on: (@date - 6.days)..@date)

      {
        period_start: @period_start,
        period_end: @period_end,
        days_elapsed: days_elapsed,
        checkins_count: checkins.count,
        checkin_streak: checkin_streak(recent_checkins),
        missed_days_count: [days_elapsed - checkins.count, 0].max,
        high_risk_days_count: checkins.count { |checkin| checkin.fatigue_risk == "high" },
        hard_training_days_count: checkins.count { |checkin| hard_training?(checkin) },
        comeback_today: comeback_today?(recent_checkins)
      }
    end

    private

    def days_elapsed
      ((@date - @period_start).to_i + 1).clamp(1, 7)
    end

    def hard_training?(checkin)
      checkin.planned_training_hard? || checkin.planned_training_long? || checkin.perceived_effort.to_i >= 8
    end

    def checkin_streak(checkins)
      dates = checkins.pluck(:checked_on).to_set
      streak = 0
      cursor = @date

      while dates.include?(cursor)
        streak += 1
        cursor -= 1.day
      end

      streak
    end

    def comeback_today?(checkins)
      dates = checkins.pluck(:checked_on).to_set
      dates.include?(@date) && !dates.include?(@date - 1.day) && dates.include?(@date - 2.days)
    end
  end
end
