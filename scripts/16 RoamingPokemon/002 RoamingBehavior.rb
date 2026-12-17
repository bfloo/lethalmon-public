module RoamingPokemon
  BEHAVIOR_HANDLERS = {
    BEHAVIOR_FLEEING => :handle_fleeing,
    BEHAVIOR_AGGRESSIVE => :handle_aggressive
  }

  module_function

  @last_setup_map_key = nil

  # Update per-frame de tous les roamings de la map courante.
  # Gère détection, déplacement, fade, et set du flag needs_battle.
  # Lance le setup à la 1re frame de chaque visite de map.
  #
  # @return [Array<Hash>] les entrées de la map courante
  def update_all
    auto_setup_if_needed
    roaming_entries = current_map_entries
    return suspend_for_day_end(roaming_entries) if PFM.game_state.is_dungeon_finished

    roaming_entries.each { |entry| update_single(entry) }
    return roaming_entries
  end

  # Court-circuite l'update quand le DJ vient de se terminer : erase tous les
  # events roaming actifs et clear leur needs_battle. Empêche le parallel
  # process de poursuivre le joueur / déclencher un combat pendant la séquence
  # de récap fin-de-journée — un Battle::Scene synchrone à ce moment interrompt
  # l'autorun de récap et provoque un freeze post-combat (même classe que le
  # double trigger_battle fixé par 175a6fc14).
  #
  # needs_battle est explicitement cleared car trigger_pending_roaming_battles
  # bail tôt sur message_window_showing SANS appeler find_pending_battle, donc
  # un flag posé pendant la séquence de récap reste latché jusqu'à fermeture
  # de la fenêtre.
  #
  # Erase temporaire (event.erase, pas $env.set_event_delete_state) : le
  # Pokémon revient au prochain chargement de la map via setup_event +
  # nouveaux Game_Event objects.
  #
  # @param entries [Array<Hash>]
  # @return [Array<Hash>]
  def suspend_for_day_end(entries)
    entries.each do |entry|
      entry[:needs_battle] = false
      event = event_for(entry)
      next unless event
      next if event.erased

      freeze_event_position(event)
      event.erase
    end
    return entries
  end

  # Setup tous les roamings de la map à la 1re frame sur cette map (ou
  # après reload / soft reset). Suit map_id ET object_id (soft reset
  # garde le même map_id mais change l'objet $game_map).
  def auto_setup_if_needed
    map_key = [$game_map.object_id, $game_map.map_id]
    return if @last_setup_map_key == map_key

    @last_setup_map_key = map_key
    @pending_result_key = nil
    @pending_result_pokemon = nil
    resolve_current_map_entries
    current_map_entries.each { |entry| setup_event(entry) }
  end

  # Update per-frame d'un roaming.
  #
  # @param data [Hash]
  # @return [void]
  def update_single(data)
    return if data[:caught]
    return if data[:fled]
    return if data[:needs_battle]

    event = event_for(data)
    return unless event
    return if event.erased

    ensure_sprite(data, event)

    distance_squared = squared_distance(event, $game_player)
    detection_radius = data[:detection_radius] || DEFAULT_DETECTION_RADIUS

    if distance_squared <= detection_radius
      handle_detected(data, event)
    elsif data[:behavior] == BEHAVIOR_FLEEING && data[:cried]
      handle_fleeing(data, event)
    else
      data[:cried] = false
      handle_idle(data, event)
    end
  end

  # Joueur dans le rayon de détection : cry + emoticon + handler de comportement.
  #
  # @param data [Hash]
  # @param event [Game_Event]
  # @return [void]
  def handle_detected(data, event)
    unless data[:cried]
      play_cry(data)
      event.emotion(:exclamation)
      data[:cried] = true
    end

    handler = BEHAVIOR_HANDLERS[data[:behavior]]
    send(handler, data, event) if handler
  end

  # Fleeing : fade + fuite. Adjacent → combat.
  # Disparaît (fled) sous FLEEING_OPACITY_VANISH.
  #
  # @param data [Hash]
  # @param event [Game_Event]
  # @return [void]
  def handle_fleeing(data, event)
    event.opacity = [event.opacity - FLEEING_OPACITY_STEP, 0].max
    if event.opacity <= FLEEING_OPACITY_VANISH
      data[:fled] = true
      event.erase
      return
    end

    return if event.moving?

    manhattan_distance = (event.x - $game_player.x).abs + (event.y - $game_player.y).abs
    if manhattan_distance <= 1
      data[:needs_battle] = true
    else
      event.move_away_from_player
    end
  end

  # Aggressive : charge le joueur. Adjacent → combat.
  #
  # @param data [Hash]
  # @param event [Game_Event]
  def handle_aggressive(data, event)
    return if event.moving?

    manhattan_distance = (event.x - $game_player.x).abs + (event.y - $game_player.y).abs
    if manhattan_distance <= 1
      data[:needs_battle] = true
    else
      event.move_toward_player
    end
  end

  # Déplacement aléatoire idle hors détection (proba 1/idle_frequency / frame).
  #
  # @param data [Hash]
  # @param event [Game_Event]
  def handle_idle(data, event)
    return if event.moving?

    frequency = data[:idle_frequency] || DEFAULT_IDLE_FREQUENCY
    return unless rand(frequency) == 0

    case rand(4)
    when 0 then event.move_down
    when 1 then event.move_left
    when 2 then event.move_right
    when 3 then event.move_up
    end
  end
end
