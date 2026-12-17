class Interpreter
  def handle_battle_group_a
    if $game_switches[975]
      handle_switch_975_a
    elsif $game_switches[974]
      handle_switch_974_a
    elsif $game_switches[973]
      handle_switch_973_a
    elsif $game_switches[972]
      handle_switch_972_a
    elsif $game_switches[971]
      handle_switch_971_a
    elsif $game_switches[970]
      handle_switch_970_a
    else
      log_error("Pas de switch actif !")
    end
  end
  # Groupe de Pêche A à 0 Badge  
  def handle_switch_975_a
    case $game_variables[989]
    when 0..10
      # Action pour la plage 0-10
      # No Poké
      MESSAGES[:no_poke] = proc { ext_text(1,0)}
      show_message(:no_poke)
    when 11..20
      # Action pour la plage 11-20
      # Magicarpe
      $wild_battle.trigger_battle_by_group(data_group(24))
      launch_common_event(1)
    when 21..30
      # Action pour les plages 21-30
      # Magicarpe et Barloche
      $wild_battle.trigger_battle_by_group(data_group(25))
      launch_common_event(1)
    when 31..40
      # Action pour les plages 31-40
      # Axoloto, Poissirène et Barloche
      $wild_battle.trigger_battle_by_group(data_group(26))
      launch_common_event(1)
    when 41..50
      # Action pour les plages 41-50
      # Ptitard, Marill et Amonita
      $wild_battle.trigger_battle_by_group(data_group(27))
      launch_common_event(1)
    when 51..60
      # Action pour les plages 51-60
      # Ramoloss, Corayon et Ptitard
      $wild_battle.trigger_battle_by_group(data_group(28))
      launch_common_event(1)
    when 61..Float::INFINITY
      # Action pour les plages 61+
      # Kokiyas et Corayon
      $wild_battle.trigger_battle_by_group(data_group(29))
      launch_common_event(1)
    end
  end
  
  # Groupe de Pêche A à 1 Badge
  def handle_switch_974_a
    case $game_variables[989]
    when 0..10
      # Action pour la plage 0-10
      # No Poké
      MESSAGES[:no_poke] = proc { ext_text(1,0)}
      show_message(:no_poke)
    when 11..20
      # Action pour la plage 11-20
      # Magicarpe
      $wild_battle.trigger_battle_by_group(data_group(151))
      launch_common_event(1)
    when 21..30
      # Action pour les plages 21-30
      # Magicarpe et Barloche
      $wild_battle.trigger_battle_by_group(data_group(152))
      launch_common_event(1)
    when 31..40
      # Action pour les plages 31-40
      # Axoloto, Poissirène et Barloche
      $wild_battle.trigger_battle_by_group(data_group(153))
      launch_common_event(1)
    when 41..50
      # Action pour les plages 41-50
      # Ptitard, Marill et Amonita
      $wild_battle.trigger_battle_by_group(data_group(154))
      launch_common_event(1)
    when 51..60
      # Action pour les plages 51-60
      # Ramoloss, Corayon et Ptitard
      $wild_battle.trigger_battle_by_group(data_group(155))
      launch_common_event(1)
    when 61..Float::INFINITY
      # Action pour les plages 61+
      # Kokiyas et Corayon
      $wild_battle.trigger_battle_by_group(data_group(156))
      launch_common_event(1)
    end
  end

    # Groupe de Pêche A à 2 Badges
    def handle_switch_973_a
      case $game_variables[989]
      when 0..10
        # Action pour la plage 0-10
        # No Poké
        MESSAGES[:no_poke] = proc { ext_text(1,0)}
        show_message(:no_poke)
      when 11..20
        # Action pour la plage 11-20
        # Magicarpe
        $wild_battle.trigger_battle_by_group(data_group(295))
        launch_common_event(1)
      when 21..30
        # Action pour les plages 21-30
        # Magicarpe et Barloche
        $wild_battle.trigger_battle_by_group(data_group(296))
        launch_common_event(1)
      when 31..40
        # Action pour les plages 31-40
        # Maraiste, Poissirène et Barloche
        $wild_battle.trigger_battle_by_group(data_group(297))
        launch_common_event(1)
      when 41..50
        # Action pour les plages 41-50
        # Ptitard, Marill et Amonita
        $wild_battle.trigger_battle_by_group(data_group(298))
        launch_common_event(1)
      when 51..60
        # Action pour les plages 51-60
        # Ramoloss, Corayon et Ptitard
        $wild_battle.trigger_battle_by_group(data_group(299))
        launch_common_event(1)
      when 61..Float::INFINITY
        # Action pour les plages 61+
        # Kokiyas et Corayon
        $wild_battle.trigger_battle_by_group(data_group(300))
        launch_common_event(1)
      end
    end

    # Groupe de Pêche A à 3 Badges
    def handle_switch_972_a
      case $game_variables[989]
      when 0..10
        # Action pour la plage 0-10
        # No Poké
        MESSAGES[:no_poke] = proc { ext_text(1,0)}
        show_message(:no_poke)
      when 11..20
        # Action pour la plage 11-20
        # Magicarpe
        $wild_battle.trigger_battle_by_group(data_group(413))
        launch_common_event(1)
      when 21..30
        # Action pour les plages 21-30
        # Magicarpe et Barloche
        $wild_battle.trigger_battle_by_group(data_group(414))
        launch_common_event(1)
      when 31..40
        # Action pour les plages 31-40
        # Maraiste, Poissirène et Barloche
        $wild_battle.trigger_battle_by_group(data_group(415))
        launch_common_event(1)
      when 41..50
        # Action pour les plages 41-50
        # Ptitard, Marill et Amonita
        $wild_battle.trigger_battle_by_group(data_group(416))
        launch_common_event(1)
      when 51..60
        # Action pour les plages 51-60
        # Ramoloss, Corayon et Ptitard
        $wild_battle.trigger_battle_by_group(data_group(417))
        launch_common_event(1)
      when 61..Float::INFINITY
        # Action pour les plages 61+
        # Kokiyas et Corayon
        $wild_battle.trigger_battle_by_group(data_group(418))
        launch_common_event(1)
      end
    end

    # Groupe de Pêche A à 4 Badges
    def handle_switch_971_a
      case $game_variables[989]
      when 0..10
        # Action pour la plage 0-10
        # No Poké
        MESSAGES[:no_poke] = proc { ext_text(1,0)}
        show_message(:no_poke)
      when 11..20
        # Action pour la plage 11-20
        # Magicarpe
        $wild_battle.trigger_battle_by_group(data_group(705))
        launch_common_event(1)
      when 21..30
        # Action pour les plages 21-30
        # Magicarpe et Barloche
        $wild_battle.trigger_battle_by_group(data_group(707))
        launch_common_event(1)
      when 31..40
        # Action pour les plages 31-40
        # Maraiste, Poissirène et Barloche
        $wild_battle.trigger_battle_by_group(data_group(709))
        launch_common_event(1)
      when 41..50
        # Action pour les plages 41-50
        # Ptitard, Marill et Amonita
        $wild_battle.trigger_battle_by_group(data_group(711))
        launch_common_event(1)
      when 51..60
        # Action pour les plages 51-60
        # Ramoloss, Corayon et Ptitard
        $wild_battle.trigger_battle_by_group(data_group(713))
        launch_common_event(1)
      when 61..Float::INFINITY
        # Action pour les plages 61+
        # Kokiyas et Corayon
        $wild_battle.trigger_battle_by_group(data_group(715))
        launch_common_event(1)
      end
    end

    # Groupe de Pêche A à 5 Badges
    def handle_switch_970_a
      case $game_variables[989]
      when 0..10
        # Action pour la plage 0-10
        # No Poké
        MESSAGES[:no_poke] = proc { ext_text(1,0)}
        show_message(:no_poke)
      when 11..20
        # Action pour la plage 11-20
        # Magicarpe
        $wild_battle.trigger_battle_by_group(data_group(706))
        launch_common_event(1)
      when 21..30
        # Action pour les plages 21-30
        # Magicarpe et Barloche
        $wild_battle.trigger_battle_by_group(data_group(708))
        launch_common_event(1)
      when 31..40
        # Action pour les plages 31-40
        # Maraiste, Poissirène et Barloche
        $wild_battle.trigger_battle_by_group(data_group(710))
        launch_common_event(1)
      when 41..50
        # Action pour les plages 41-50
        # Ptitard, Marill et Amonita
        $wild_battle.trigger_battle_by_group(data_group(712))
        launch_common_event(1)
      when 51..60
        # Action pour les plages 51-60
        # Ramoloss, Corayon et Ptitard
        $wild_battle.trigger_battle_by_group(data_group(714))
        launch_common_event(1)
      when 61..Float::INFINITY
        # Action pour les plages 61+
        # Kokiyas et Corayon
        $wild_battle.trigger_battle_by_group(data_group(716))
        launch_common_event(1)
      end
    end
end
