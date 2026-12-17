class Interpreter
  # Interaction with an altar (Call Script of CelebiAltar_morning, _day, _evening & _night)
  def celebi_altar_use
    CelebiAltars.use_altar(self, @event_id)
  end

  # Interaction with the great altar: inscription or boss battle against Celebi (Call Script of CelebiAltar_center)
  # @note The next commands of the event are executed after the battle (see celebi_altar_ko?)
  def celebi_altar_center
    CelebiAltars.clear_outcome
    return unless CelebiAltars.use_center(self)

    $game_variables[314] = $game_variables[988]
    $game_switches[Yuki::Sw::BT_NoEscape] = true
    handle_boss_fight(CelebiAltars::BOSS_FIGHT, battle_id: CelebiAltars::BATTLE_ID)
  end

  # Tell if Celebi was just beaten on the great altar (Conditional Branch)
  # @return [Boolean]
  def celebi_altar_ko?
    return CelebiAltars.outcome?(:ko)
  end

  # Tell if Celebi was just caught on the great altar (Conditional Branch)
  # @return [Boolean]
  def celebi_altar_caught?
    return CelebiAltars.outcome?(:caught)
  end

  # Tell if Celebi just fled from the great altar battle (Conditional Branch)
  # @return [Boolean]
  def celebi_altar_fled?
    return CelebiAltars.outcome?(:fled)
  end
end
