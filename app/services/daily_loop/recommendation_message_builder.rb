module DailyLoop
  class RecommendationMessageBuilder
    MESSAGES = {
      rest: [
        "Recuperacao inteligente",
        "Hoje seu corpo parece pedir uma pausa real. Descansar agora tambem protege sua consistencia.",
        "Sono, energia e fadiga indicam risco alto. O melhor treino de hoje pode ser recuperar."
      ],
      switch_to_recovery: [
        "Troque por recuperacao",
        "Hoje vale manter o habito sem acumular desgaste. Uma sessao leve ajuda a preservar a semana.",
        "Seu check-in mostra sinais de carga alta. Reduzir agora aumenta a chance de voltar melhor amanha."
      ],
      reduce_intensity: [
        "Ajuste recomendado",
        "O plano pode continuar, mas em intensidade menor. Consistencia tambem e saber dosar.",
        "Treino exigente com recuperacao baixa aumenta risco de fadiga. Melhor transformar em leve."
      ],
      reduce_duration: [
        "Encurte sem abandonar",
        "Hoje nao precisa ser perfeito. Um treino menor ainda mantem o ciclo vivo.",
        "Seu tempo real esta curto. Reduzir duracao e melhor do que sumir da rotina."
      ],
      minimum_viable_workout: [
        "Treino minimo viavel",
        "Faca algo pequeno e facil hoje. A vitoria e continuar aparecendo.",
        "Pouco tempo e rotina cheia pedem simplicidade. Mantenha o habito vivo."
      ],
      celebrate_consistency: [
        "Semana ganhando forma",
        "Voce esta construindo uma boa sequencia. Continue tomando decisoes sustentaveis.",
        "Aparecer com regularidade e o progresso principal desta fase."
      ],
      keep_plan: [
        "Plano mantido",
        "Seu check-in esta favoravel. Execute com controle e registre como se sentiu depois.",
        "Energia e recuperacao estao boas hoje. Siga o plano sem transformar tudo em teste."
      ]
    }.freeze

    def self.call(action)
      title, message, reason = MESSAGES.fetch(action.to_sym)
      { title: title, message: message, reason: reason }
    end
  end
end
