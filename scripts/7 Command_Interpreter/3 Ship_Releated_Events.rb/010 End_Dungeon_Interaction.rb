class Interpreter

  MAP_ID_HUB       = 24
  EVENT_ID_THANIEL = 45
  EVENT_ID_RAPHAEL = 6
  DUNGEON_CYCLE_COUNT = 3

  def end_dungeon_interactions
    dungeons_visited = $game_variables[Yuki::Var::Dungeon_Visited]

    handle_thaniel_event(dungeons_visited)

    if dungeons_visited >= DUNGEON_CYCLE_COUNT
      if $game_switches[Yuki::Sw::INFINITE_MODE]
        handle_infinite_mode_cycle
      else
        handle_raphael_event
      end
      $game_variables[Yuki::Var::Dungeon_Visited] = 0
    end
  end

  private

  def handle_thaniel_event(dungeons_visited)
    return unless $game_switches[Yuki::Sw::THANIEL_AT_HUB]

    if $game_switches[Yuki::Sw::BT_Defeat]
      $game_switches[Yuki::Sw::THANIEL_AFTER_LOSS] = true
    end

    # return true/false if last dungeon was the third one
    last_dungeon = dungeons_visited >= DUNGEON_CYCLE_COUNT

    if $game_switches[Yuki::Sw::DISCOVERY_MODE] || !last_dungeon
      puts "Thaniel 1"
      set_self_switch(true, "A", EVENT_ID_THANIEL, MAP_ID_HUB)
    end
  end

  def handle_infinite_mode_cycle
    # Permet de réactiver l'Explo Extender si le joueur a déjà fait un cycle en mode infini
    $game_switches[Yuki::Sw::Explo_Extender_Used] = false

    # Recharge les tickets uniquement si le joueur n'a pas déjà la version infinie
    shop = PFM.game_state.shop
    shop.refill_limited_shop(:shop_upgrade, [:ticket_retour],  [1]) unless $bag.has_item?(:t_retour_infini)
    shop.refill_limited_shop(:shop_upgrade, [:ticket_planete], [1]) unless $bag.has_item?(:t_planete_infini)
  end

  def handle_raphael_event
    e4_fight = $game_variables[Yuki::Var::Badge_Count] == 5

    if e4_fight && !$game_switches[Yuki::Sw::RAPHAEL_ASKED_E4] && $game_switches[Yuki::Sw::DISCOVERY_MODE]
      set_self_switch(true, "A", EVENT_ID_THANIEL, MAP_ID_HUB) if $game_switches[Yuki::Sw::THANIEL_AT_HUB]
      $game_switches[Yuki::Sw::RAPHAEL_ASKED_E4] = true
      return
    end

    set_self_switch(true, "B", EVENT_ID_RAPHAEL, MAP_ID_HUB)
  end

end