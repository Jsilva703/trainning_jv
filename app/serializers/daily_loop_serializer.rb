class DailyLoopSerializer
  def initialize(context)
    @context = context
  end

  def as_json(*)
    {
      date: @context[:date],
      has_checked_in_today: @context[:has_checked_in_today],
      checkin: serialize_checkin,
      recommendation: serialize_recommendation,
      consistency_score: @context[:consistency_score]
    }
  end

  private

  def serialize_checkin
    return nil unless @context[:checkin]

    DailyCheckinSerializer.new(@context[:checkin]).as_json
  end

  def serialize_recommendation
    return nil unless @context[:recommendation]

    DailyRecommendationSerializer.new(@context[:recommendation]).as_json
  end
end
