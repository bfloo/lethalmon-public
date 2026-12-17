class Interpreter

  def gym_already_won?
    gym_memory = $game_variables[Yuki::Var::GYM_MEMORY]
    return false if gym_memory == 0

    gym_data = $lethalmon_state[:gym_ids].find { |gym| gym[:id] == gym_memory }
    return false unless gym_data

    $type_won.list_types.include?(gym_data[:type_symbol])
  end

  def raphael_badges_messages
    explo_left_before_gym = 3 - $game_variables[Yuki::Var::Dungeon_Visited]
    PFM::Text.set_variable("[BEFORE GYM]", explo_left_before_gym)
    case $game_variables[Yuki::Var::Badge_Count]
    when 1
      $scene.display_message(ext_text(23, 147))
    when 2..4
      $scene.display_message(ext_text(23, 148))
    when 5
      message_id = $game_switches[Yuki::Sw::GOOD_ENDING] ? 7 : 13
      $scene.display_message(ext_text(69, message_id))
      $scene.display_message(ext_text(63, 102))
      PFM::Text.reset_variables
      return
    end
  
    $scene.display_message(ext_text(63, 101))
    $scene.display_message(ext_text(23, 149))
    PFM::Text.reset_variables
  end

  def raphael_waiting_messages
    case $game_variables[Yuki::Var::Badge_Count]
    when 0..4
      $scene.display_message(ext_text(23, 150))
    when 5
      message_id = $game_switches[Yuki::Sw::GOOD_ENDING] ? 7 : 13
      $scene.display_message(ext_text(69, message_id))
    end
  end

  def raphael_battle_messages
    case $game_variables[Yuki::Var::Badge_Count]
    when 0..4
      $scene.display_message(ext_text(23, 151))
      $game_switches[Yuki::Sw::GYM_FIGHT_NOW] = true
    when 5
      $scene.display_message(ext_text(69, 12))
      $game_switches[Yuki::Sw::E4_FIGHT_NOW] = true
      $game_switches[Yuki::Sw::RAPHAEL_ASKED_E4] = true
    end
  end

  def handle_discovery_mode
    # Si un combat est déjà planifié, proposer d'annuler pour repartir en expédition
    if $game_switches[Yuki::Sw::E4_FIGHT_NOW]
      raphael_exploration_messages(:e4)
      return
    elsif $game_switches[Yuki::Sw::GYM_FIGHT_NOW]
      raphael_exploration_messages(:gym)
      return
    end

    case $game_variables[Yuki::Var::Badge_Count]
    when 0..4 then handle_gym_fight_choice
    when 5    then handle_e4_fight_choice
    end
  end

  # Bascule expédition / Conseil 4 disponible en mode infini (postgame).
  # Pas de palier de badges à gérer ici (toujours 5 en infini) : on ne traite
  # que le toggle E4, réutilisant les mêmes textes/switches que le mode découverte.
  def handle_infinite_mode
    if $game_switches[Yuki::Sw::E4_FIGHT_NOW]
      raphael_exploration_messages(:e4)
    else
      handle_e4_fight_choice
    end
  end

  private

  def handle_gym_fight_choice
    return unless player_confirms?(ext_text(23, 178))
    return warn_planet_ticket_pending if $game_switches[Yuki::Sw::PLANET_CHOSEN]

    $game_switches[Yuki::Sw::GYM_FIGHT_NOW] = true

    gym_memory = $game_variables[Yuki::Var::GYM_MEMORY]
    if gym_memory != 0
      $game_variables[Yuki::Var::IDtpMap] = gym_memory
      $scene.display_message(ext_text(23, 182))
    else
      $scene.display_message(ext_text(23, 179))
    end
  end

  def handle_e4_fight_choice
    return unless player_confirms?(ext_text(69, 14))
    return warn_planet_ticket_pending if $game_switches[Yuki::Sw::PLANET_CHOSEN]

    $game_switches[Yuki::Sw::E4_FIGHT_NOW] = true
    $game_switches[Yuki::Sw::RAPHAEL_ASKED_E4] = true
    $scene.display_message(ext_text(23, 179))
  end

  def raphael_exploration_messages(fight_type)
    raise ArgumentError, "fight_type invalide: #{fight_type}" unless %i[gym e4].include?(fight_type)
    return unless player_confirms?(ext_text(23, 180))

    $scene.display_message(ext_text(23, 179))

    case fight_type
    when :gym
      $game_switches[Yuki::Sw::GYM_FIGHT_NOW] = false
      $game_variables[Yuki::Var::GYM_MEMORY] = $game_variables[Yuki::Var::IDtpMap] if $game_switches[Yuki::Sw::LOST_AND_COMEBACK]
    when :e4
      $game_switches[Yuki::Sw::E4_FIGHT_NOW] = false
    end
  end

  # Affiche une question Oui/Non et retourne true si le joueur confirme
  def player_confirms?(message)
    yes_no = [ext_text(24, 0), ext_text(24, 1)]
    choice(26, 2, *yes_no)
    $scene.display_message(message)
    $game_variables[26] == 1
  end

  def warn_planet_ticket_pending
    $scene.display_message(ext_text(23, 181))
  end
end