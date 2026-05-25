class ConsistencyScoreSerializer
  def initialize(score)
    @score = score
  end

  def as_json(*)
    @score
  end
end
