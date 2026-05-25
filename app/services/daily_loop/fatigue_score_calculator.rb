module DailyLoop
  class FatigueScoreCalculator
    WEIGHTS = {
      energy: 20,
      sleep: 20,
      fatigue: 25,
      soreness: 15,
      stress: 10,
      motivation: 10
    }.freeze

    def initialize(checkin)
      @checkin = checkin
    end

    def call
      [
        low_energy_risk * WEIGHTS[:energy],
        poor_sleep_risk * WEIGHTS[:sleep],
        fatigue_risk * WEIGHTS[:fatigue],
        soreness_risk * WEIGHTS[:soreness],
        stress_risk * WEIGHTS[:stress],
        low_motivation_risk * WEIGHTS[:motivation]
      ].sum.round.clamp(0, 100)
    end

    def risk_level
      case call
      when 65..100 then "high"
      when 35..64 then "medium"
      else "low"
      end
    end

    private

    def low_energy_risk
      inverse_scale(@checkin.energy_level)
    end

    def poor_sleep_risk
      inverse_scale(@checkin.sleep_quality)
    end

    def fatigue_risk
      scale(@checkin.fatigue_level)
    end

    def soreness_risk
      scale(@checkin.muscle_soreness)
    end

    def stress_risk
      scale(@checkin.stress_level)
    end

    def low_motivation_risk
      inverse_scale(@checkin.motivation_level)
    end

    def scale(value)
      value.to_i / 5.0
    end

    def inverse_scale(value)
      (6 - value.to_i) / 5.0
    end
  end
end
