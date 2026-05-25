class AdminAthleteSerializer
  def initialize(user)
    @user = user
  end

  def as_json(*)
    {
      id: @user.id,
      name: @user.name,
      email: @user.email,
      role: @user.role,
      onboarding_completed: onboarding_completed?,
      last_checkin_on: last_checkin&.checked_on,
      current_consistency_score: consistency_score,
      strava_connected: @user.integration_accounts.strava.exists?,
      created_at: @user.created_at
    }
  end

  private

  def onboarding_completed?
    profile = @user.athlete_profile
    return false unless profile

    profile.primary_sport.present? &&
      profile.experience_level.present? &&
      profile.main_goal.present? &&
      profile.main_obstacle.present?
  end

  def last_checkin
    @last_checkin ||= @user.daily_checkins.order(checked_on: :desc).first
  end

  def consistency_score
    DailyLoop::ConsistencyScoreCalculator.new(user: @user, date: Date.current).call[:score]
  end
end
