class DailyCheckinSerializer
  def initialize(checkin)
    @checkin = checkin
  end

  def as_json(*)
    {
      id: @checkin.id,
      checked_on: @checkin.checked_on,
      energy_level: @checkin.energy_level,
      sleep_quality: @checkin.sleep_quality,
      fatigue_level: @checkin.fatigue_level,
      stress_level: @checkin.stress_level,
      muscle_soreness: @checkin.muscle_soreness,
      motivation_level: @checkin.motivation_level,
      available_minutes: @checkin.available_minutes,
      planned_training: @checkin.planned_training,
      training_completed: @checkin.training_completed,
      training_perception: @checkin.training_perception,
      perceived_effort: @checkin.perceived_effort,
      mood: @checkin.mood,
      notes: @checkin.notes,
      fatigue_score: @checkin.fatigue_score,
      fatigue_risk: @checkin.fatigue_risk
    }
  end
end
