module DailyLoop
  class RecommendationEngine
    def initialize(user:, checkin:, date: Date.current)
      @user = user
      @checkin = checkin
      @date = date
      @weekly_context = WeeklyContextBuilder.new(user: user, date: date).call
      @fatigue_score = FatigueScoreCalculator.new(checkin).call
    end

    def call
      action = recommended_action
      message = RecommendationMessageBuilder.call(action)

      @user.daily_recommendations.find_or_initialize_by(recommended_on: @date).tap do |recommendation|
        recommendation.assign_attributes(
          daily_checkin: @checkin,
          planned_session: planned_session,
          recommended_action: action,
          fatigue_score: @fatigue_score,
          risk_level: risk_level,
          consistency_context: consistency_context,
          title: message[:title],
          message: message[:message],
          reason: message[:reason],
          suggested_duration_minutes: suggested_duration_minutes(action),
          suggested_intensity: suggested_intensity(action),
          generated_at: Time.current,
          accepted_at: nil,
          dismissed_at: nil
        )
        recommendation.save!
      end
    end

    private

    def recommended_action
      return "rest" if severe_recovery_risk?
      return "switch_to_recovery" if high_soreness?
      return "minimum_viable_workout" if stressed_with_little_time?
      return "reduce_intensity" if demanding_training_with_high_fatigue?
      return "switch_to_recovery" if overload_risk?
      return "celebrate_consistency" if strong_checkin_streak?
      return "keep_plan" if ready_to_train?
      return "reduce_duration" if little_time?

      "minimum_viable_workout"
    end

    def severe_recovery_risk?
      @checkin.sleep_quality <= 2 && @checkin.energy_level <= 2 && @fatigue_score >= 65
    end

    def high_soreness?
      @checkin.muscle_soreness >= 4 && @fatigue_score >= 55
    end

    def stressed_with_little_time?
      @checkin.stress_level >= 4 && @checkin.available_minutes.to_i.positive? && @checkin.available_minutes < 30
    end

    def demanding_training_with_high_fatigue?
      (@checkin.planned_training_hard? || @checkin.planned_training_long?) && @fatigue_score >= 55
    end

    def overload_risk?
      @weekly_context[:high_risk_days_count] >= 2 && @weekly_context[:hard_training_days_count] >= 2
    end

    def strong_checkin_streak?
      @weekly_context[:checkin_streak] >= 4 && @fatigue_score < 65
    end

    def ready_to_train?
      @fatigue_score < 35 && @checkin.energy_level >= 4 && @checkin.sleep_quality >= 4
    end

    def little_time?
      @checkin.available_minutes.to_i.positive? && @checkin.available_minutes < 40
    end

    def risk_level
      FatigueScoreCalculator.new(@checkin).risk_level
    end

    def consistency_context
      return "strong" if @weekly_context[:checkin_streak] >= 4
      return "rebuilding" if @weekly_context[:missed_days_count] >= 2

      "steady"
    end

    def planned_session
      @user.planned_sessions.find_by(scheduled_on: @date)
    end

    def suggested_duration_minutes(action)
      case action
      when "rest" then 0
      when "switch_to_recovery" then [@checkin.available_minutes || 30, 30].min
      when "minimum_viable_workout" then [@checkin.available_minutes || 20, 20].min
      when "reduce_duration" then [@checkin.available_minutes || 30, 30].min
      when "reduce_intensity" then [@checkin.available_minutes || planned_session&.duration_minutes || 35, 45].min
      else
        planned_session&.duration_minutes || @checkin.available_minutes
      end
    end

    def suggested_intensity(action)
      case action
      when "rest" then "rest"
      when "switch_to_recovery" then "recovery"
      when "reduce_intensity", "reduce_duration", "minimum_viable_workout" then "easy"
      else
        planned_session&.intensity || "moderate"
      end
    end
  end
end
