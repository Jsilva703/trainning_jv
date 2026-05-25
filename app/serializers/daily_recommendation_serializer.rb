class DailyRecommendationSerializer
  def initialize(recommendation)
    @recommendation = recommendation
  end

  def as_json(*)
    {
      id: @recommendation.id,
      recommended_on: @recommendation.recommended_on,
      recommended_action: @recommendation.recommended_action,
      fatigue_score: @recommendation.fatigue_score,
      risk_level: @recommendation.risk_level,
      consistency_context: @recommendation.consistency_context,
      title: @recommendation.title,
      message: @recommendation.message,
      reason: @recommendation.reason,
      suggested_duration_minutes: @recommendation.suggested_duration_minutes,
      suggested_intensity: @recommendation.suggested_intensity,
      accepted_at: @recommendation.accepted_at,
      dismissed_at: @recommendation.dismissed_at,
      generated_at: @recommendation.generated_at
    }
  end
end
