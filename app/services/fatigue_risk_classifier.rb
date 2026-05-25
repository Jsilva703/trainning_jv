class FatigueRiskClassifier
  def initialize(energy_level:, sleep_quality:, stress_level:, muscle_soreness:)
    @energy_level = energy_level.to_i
    @sleep_quality = sleep_quality.to_i
    @stress_level = stress_level.to_i
    @muscle_soreness = muscle_soreness.to_i
  end

  def call
    score = (6 - @energy_level) + (6 - @sleep_quality) + @stress_level + @muscle_soreness

    case score
    when 16.. then "high"
    when 11..15 then "medium"
    else "low"
    end
  end
end
