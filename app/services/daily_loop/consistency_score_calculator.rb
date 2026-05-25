require "set"

module DailyLoop
  class ConsistencyScoreCalculator
    CLASSIFICATIONS = [
      [90, "balanced"],
      [75, "strong"],
      [60, "steady"],
      [40, "inconsistent"],
      [0, "rebuilding"]
    ].freeze

    def initialize(user:, date: Date.current)
      @user = user
      @date = date
      @period_start = date.beginning_of_week
      @period_end = date.end_of_week
      @checkins = user.daily_checkins.where(checked_on: @period_start..date).order(:checked_on).to_a
    end

    def call
      score = weighted_score.round.clamp(0, 100)

      {
        period_start: @period_start,
        period_end: @period_end,
        score: score,
        classification: classification_for(score),
        checkin_adherence: checkin_adherence.round,
        training_adherence: training_adherence.round,
        recovery_balance: recovery_balance.round,
        comeback_score: comeback_score.round,
        overload_safety: overload_safety.round,
        streak_days: streak_days,
        message: message_for(score)
      }
    end

    private

    def weighted_score
      (checkin_adherence * 0.30) +
        (training_adherence * 0.25) +
        (recovery_balance * 0.20) +
        (comeback_score * 0.15) +
        (overload_safety * 0.10)
    end

    def days_elapsed
      ((@date - @period_start).to_i + 1).clamp(1, 7)
    end

    def checkin_adherence
      return 0 if days_elapsed.zero?

      (@checkins.count.to_f / days_elapsed) * 100
    end

    def training_adherence
      return 50 if @checkins.empty?

      values = @checkins.map do |checkin|
        case checkin.training_completed
        when "completed_as_planned" then 100
        when "completed_adjusted" then 85
        when "replaced_with_recovery" then 75
        when "skipped" then 45
        else 60
        end
      end

      average(values)
    end

    def recovery_balance
      return 50 if @checkins.empty?

      values = @checkins.map do |checkin|
        recommendation = checkin.daily_recommendation

        if recommendation&.recommended_action_rest? || recommendation&.recommended_action_switch_to_recovery?
          recovery_respected?(checkin) ? 100 : 35
        elsif checkin.fatigue_risk == "high" && hard_training?(checkin)
          30
        else
          80
        end
      end

      average(values)
    end

    def comeback_score
      return 60 if @checkins.empty?

      dates = @checkins.map(&:checked_on).to_set
      comeback_events = (1..days_elapsed - 1).count do |offset|
        missed_day = @period_start + offset.days - 1.day
        comeback_day = missed_day + 1.day
        !dates.include?(missed_day) && dates.include?(comeback_day)
      end

      return 75 if comeback_events.positive?
      return 100 if @checkins.count == days_elapsed

      50
    end

    def overload_safety
      risky_days = @checkins.count { |checkin| checkin.fatigue_risk == "high" && hard_training?(checkin) }
      [100 - (risky_days * 25), 25].max
    end

    def streak_days
      dates = @checkins.map(&:checked_on).to_set
      streak = 0
      cursor = @date

      while dates.include?(cursor)
        streak += 1
        cursor -= 1.day
      end

      streak
    end

    def hard_training?(checkin)
      checkin.planned_training_hard? || checkin.planned_training_long? || checkin.perceived_effort.to_i >= 8
    end

    def recovery_respected?(checkin)
      checkin.training_completed_replaced_with_recovery? ||
        checkin.training_completed_completed_adjusted? ||
        checkin.training_completed_not_yet?
    end

    def average(values)
      values.sum.to_f / values.size
    end

    def classification_for(score)
      CLASSIFICATIONS.find { |threshold, _| score >= threshold }.last
    end

    def message_for(score)
      case classification_for(score)
      when "balanced" then "Excelente equilibrio entre presenca, treino e recuperacao."
      when "strong" then "Semana forte e sustentavel."
      when "steady" then "Boa base de consistencia. Ajustes pequenos mantem o progresso."
      when "inconsistent" then "Voce apareceu em alguns dias. Vamos simplificar a proxima decisao."
      else "Semana de reconstrucao. O foco e voltar ao ciclo."
      end
    end
  end
end
