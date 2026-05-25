class TodayRecommendation
  def initialize(user:, date: Date.current)
    @user = user
    @date = date
  end

  def call
    checkin = @user.daily_checkins.find_by(checked_on: @date)
    session = current_session

    return no_session_payload(checkin) if session.blank?
    return missing_checkin_payload(session) if checkin.blank?

    recommendation_for(session, checkin)
  end

  private

  def current_session
    @user.planned_sessions.find_by(scheduled_on: @date)
  end

  def no_session_payload(checkin)
    {
      action: "protect_recovery",
      title: "Dia sem treino planejado",
      message: checkin&.fatigue_risk == "high" ? "Use hoje para recuperar de verdade." : "Mantenha um habito leve: mobilidade, caminhada ou preparacao da semana.",
      fatigue_risk: checkin&.fatigue_risk
    }
  end

  def missing_checkin_payload(session)
    {
      action: "checkin_required",
      title: "Faca o check-in antes de decidir",
      message: "Responda energia, sono, estresse e dores para ajustar o treino de hoje com contexto.",
      planned_session_id: session.id
    }
  end

  def recommendation_for(session, checkin)
    case checkin.fatigue_risk
    when "high"
      {
        action: session.hard? ? "reduce_or_rest" : "reduce",
        title: "Ajuste recomendado",
        message: "Sua fadiga esta alta. Melhor reduzir a carga ou trocar por recuperacao para preservar a semana.",
        planned_session_id: session.id,
        fatigue_risk: checkin.fatigue_risk
      }
    when "medium"
      {
        action: session.hard? ? "reduce_intensity" : "keep_easy",
        title: "Treine com controle",
        message: "Da para manter o habito, mas sem transformar hoje em teste de performance.",
        planned_session_id: session.id,
        fatigue_risk: checkin.fatigue_risk
      }
    else
      {
        action: "keep_plan",
        title: "Plano mantido",
        message: "Seu check-in esta favoravel. Execute o treino planejado e registre como se sentiu depois.",
        planned_session_id: session.id,
        fatigue_risk: checkin.fatigue_risk
      }
    end
  end
end
