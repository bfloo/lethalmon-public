module Scheduler
  # Handle End Game After Credits
  add_proc(:on_warp_process, ::Scene_Map, 'Handle ID 0 Discovery Run', 10) do
    if $game_switches[Yuki::Sw::HARDCORE_MODE]
      $options.battle_mode = false
    end
  end

  # Handle End Game After Credits
  add_proc(:on_init, ::Scene_Map, 'Handle ID 0 Discovery Run', 10) do
    if $game_map.map_id == 0
      faced_gyms = $lethalmon_state[:gym_ids].select { |g| g[:faced] }
      badge_count = $game_variables[Yuki::Var::Badge_Count]

      if faced_gyms.size > badge_count
        won_types = $type_won.list_types
        missing = faced_gyms.find { |g| !won_types.include?(g[:type_symbol]) }
        if missing
          $game_switches[Yuki::Sw::LOST_AND_COMEBACK] = true
          $game_variables[Yuki::Var::IDtpMap] = missing[:id]
        end
      end
      $game_self_switches[[24, 10, "A"]] = true
      $game_temp.player_transferring = true
      $game_temp.player_new_map_id = 24
      $game_temp.player_new_x = 41
      $game_temp.player_new_y = 17
    end
  end

  # Handle End Game After Credits
  add_proc(:on_warp_process, ::Scene_Map, 'Handle ID 0 Discovery Run', 10) do
    if $game_map.map_id == 0
      faced_gyms = $lethalmon_state[:gym_ids].select { |g| g[:faced] }
      badge_count = $game_variables[Yuki::Var::Badge_Count]

      if faced_gyms.size > badge_count
        won_types = $type_won.list_types
        missing = faced_gyms.find { |g| !won_types.include?(g[:type_symbol]) }
        if missing
          $game_switches[Yuki::Sw::LOST_AND_COMEBACK] = true
          $game_variables[Yuki::Var::IDtpMap] = missing[:id]
        end
      end
      $game_self_switches[[24, 10, "A"]] = true
      $game_temp.player_transferring = true
      $game_temp.player_new_map_id = 24
      $game_temp.player_new_x = 41
      $game_temp.player_new_y = 17
    end
  end

  # Handle End Game After Credits
  add_proc(:on_init, ::Scene_Map, 'Handle End Game After Credits', 0) do
    if $game_switches[Yuki::Sw::GOT_CREDIT] && !$game_switches[Yuki::Sw::INFINITE_MODE] && !$game_switches[Yuki::Sw::RETRY_E4]
      puts "proc credit"
      $game_system.map_interpreter.launch_common_event(93)
    end
  end

  # Ajout en repeatable pour les anciennes saves en mode infini qui vienne du mode classique
  add_proc(:on_init, ::Scene_Map, 'Handle End Game After Credits', 5) do
    if $game_switches[Yuki::Sw::INFINITE_MODE]
      Dungeon.force_repeatable_new
    end
  end

  # Le tri des entrées hors dex régional est désormais une invariante du
  # payload, appliquée à l'écriture par PokedexPayload.partition_by_scope
  # (déplacement vers non_dex_*, sans suppression), au lieu d'être rejoué à
  # chaque changement de carte.

  # Met à jour la structure de gym_ids dans lethalmon_state
  # Gyms.synchronize applique aussi l'invariant des CT bonus, ce qui remet d'aplomb
  # les anciennes sauvegardes (ancien correctif Vol compris)
  add_proc(:on_init, ::Scene_Map, 'Update lethalmon state "gym_ids"', 0) do
    if $lethalmon_state[:gym_ids].is_a?(Array)
      Gyms.synchronize
    else
      Gyms.init_gyms
    end
    log_info('Lethalmon gym_ids state updated.')
  end

  add_proc(:on_init, ::Scene_Map, 'Update lethalmon state "donjon_ids"', 0) do
    Dungeon.synchronize if $lethalmon_state[:dungeon_ids].is_a?(Array)
    log_info('Lethalmon donjon_ids state updated.')
  end

  add_proc(:on_init, ::Scene_Map, 'Initialize lethalmon state', 0) do
    $lethalmon_state[:claimed_gifts] ||= [] if $lethalmon_state[:claimed_gifts].nil?
    log_info('Lethalmon state initialized with claimed_gifts.')
  end

  add_proc(:on_init, ::Scene_Map, 'Initialize or synchronize roaming pokemon state', 0) do
    if $lethalmon_state[:roaming_pokemon].nil?
      RoamingPokemon.init_roaming_pokemon
      log_info('Roaming pokemon state initialized.')
    else
      RoamingPokemon.synchronize
      log_info('Roaming pokemon state synchronized.')
    end
  end
end
