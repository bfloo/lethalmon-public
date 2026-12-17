class Interpreter
  def handle_battle_group_b
    if $game_switches[975]
      handle_switch_975_b
    elsif $game_switches[974]
      handle_switch_974_b
    elsif $game_switches[973]
      handle_switch_973_b
    elsif $game_switches[972]
      handle_switch_972_b
    elsif $game_switches[971]
      handle_switch_971_b
    elsif $game_switches[970]
      handle_switch_970_b
    else
      log_error("Pas de switch actif !")
    end
  end
  # Groupe de Pêche B à 0 Badge  
  def handle_switch_975_b
    case $game_variables[989]
    when 0..10
      # Action pour la plage 0-10
      MESSAGES[:no_poke] = proc { ext_text(1,0)}
      show_message(:no_poke)
    when 11..30
      # Action pour la plage 11-30
      $wild_battle.trigger_battle_by_group(data_group(514))
      launch_common_event(1)
    when 31..50
      # Action pour les plages 31-50
      $wild_battle.trigger_battle_by_group(data_group(515))
      launch_common_event(1)
    when 51..Float::INFINITY
      # Action pour les plages 51+
      $wild_battle.trigger_battle_by_group(data_group(516))
      launch_common_event(1)
    end
  end
  
  # Groupe de Pêche B à 1 Badge  
  def handle_switch_974_b
    case $game_variables[989]
    when 0..10
      # Action pour la plage 0-10
      MESSAGES[:no_poke] = proc { ext_text(1,0)}
      show_message(:no_poke)
    when 11..30
      # Action pour la plage 11-30
      $wild_battle.trigger_battle_by_group(data_group(517))
      launch_common_event(1)
    when 31..50
      # Action pour les plages 31-50
      $wild_battle.trigger_battle_by_group(data_group(518))
      launch_common_event(1)
    when 51..Float::INFINITY
      # Action pour les plages 51+
      $wild_battle.trigger_battle_by_group(data_group(519))
      launch_common_event(1)
    end
  end

  # Groupe de Pêche B à 2 Badges
  def handle_switch_973_b
    case $game_variables[989]
    when 0..10
      # Action pour la plage 0-10
      MESSAGES[:no_poke] = proc { ext_text(1,0)}
      show_message(:no_poke)
    when 11..30
      # Action pour la plage 11-30
      $wild_battle.trigger_battle_by_group(data_group(520))
      launch_common_event(1)
    when 31..50
      # Action pour les plages 31-50
      $wild_battle.trigger_battle_by_group(data_group(521))
      launch_common_event(1)
    when 51..Float::INFINITY
      # Action pour les plages 51+
      $wild_battle.trigger_battle_by_group(data_group(522))
      launch_common_event(1)
    end
  end

  # Groupe de Pêche B à 3 Badges
  def handle_switch_972_b
    case $game_variables[989]
    when 0..10
      # Action pour la plage 0-10
      MESSAGES[:no_poke] = proc { ext_text(1,0)}
      show_message(:no_poke)
    when 11..30
      # Action pour la plage 11-30
      $wild_battle.trigger_battle_by_group(data_group(523))
      launch_common_event(1)
    when 31..50
      # Action pour les plages 31-50
      $wild_battle.trigger_battle_by_group(data_group(524))
      launch_common_event(1)
    when 51..Float::INFINITY
      # Action pour les plages 51+
      $wild_battle.trigger_battle_by_group(data_group(525))
      launch_common_event(1)
    end
  end

  # Groupe de Pêche B à 4 Badges
  def handle_switch_971_b
    case $game_variables[989]
    when 0..10
      # Action pour la plage 0-10
      MESSAGES[:no_poke] = proc { ext_text(1,0)}
      show_message(:no_poke)
    when 11..30
      # Action pour la plage 11-30
      $wild_battle.trigger_battle_by_group(data_group(717))
      launch_common_event(1)
    when 31..50
      # Action pour les plages 31-50
      $wild_battle.trigger_battle_by_group(data_group(719))
      launch_common_event(1)
    when 51..Float::INFINITY
      # Action pour les plages 51+
      $wild_battle.trigger_battle_by_group(data_group(721))
      launch_common_event(1)
    end
  end

  # Groupe de Pêche B à 5 Badges
  def handle_switch_970_b
    case $game_variables[989]
    when 0..10
      # Action pour la plage 0-10
      MESSAGES[:no_poke] = proc { ext_text(1,0)}
      show_message(:no_poke)
    when 11..30
      # Action pour la plage 11-30
      $wild_battle.trigger_battle_by_group(data_group(718))
      launch_common_event(1)
    when 31..50
      # Action pour les plages 31-50
      $wild_battle.trigger_battle_by_group(data_group(720))
      launch_common_event(1)
    when 51..Float::INFINITY
      # Action pour les plages 51+
      $wild_battle.trigger_battle_by_group(data_group(722))
      launch_common_event(1)
    end
  end
end
