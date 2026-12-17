class Interpreter
  # Pêche depuis le spot courant (joue toute la session dans un interpreter enfant en Fiber)
  # @param pool_name [Symbol] :a, :b ou :tutorial (cf. Fishing::POOLS)
  def start_fishing(pool_name = :a)
    pool = Fishing.pool(pool_name)
    return log_error("Pool de pêche inconnu : #{pool_name.inspect}") unless pool

    @child_interpreter = Fishing::SessionInterpreter.new(@depth + 1)
    @child_interpreter.setup([], @event_id, proc { fishing_session(pool) })
  end

  private

  # Déroulé complet d'une pêche (dans la Fiber)
  # @param pool [Hash]
  def fishing_session(pool)
    return unless fishing_ready?(pool)

    @fishing_map_id = $game_map.map_id
    fishing_cast
    outcome = fishing_wait_for_bite
    tier = minigame = nil
    if outcome == :hooked
      tier = Fishing.roll_tier(pool)
      shiny = Fishing::Rewards.roll_shiny(pool)
      fishing_bite_text
      minigame = fishing_play(fishing_minigame_tier(tier, shiny))
    end
    fishing_conclude(pool, tier, outcome, minigame)
  end

  # Palier du minijeu avec les améliorations équipées et le bonus shiny
  # @param tier [Hash]
  # @param shiny [Boolean]
  # @return [Hash]
  def fishing_minigame_tier(tier, shiny)
    tier = tier.merge(bar_bonus: Fishing::Upgrades.bar_bonus, loss_multiplier: Fishing::Upgrades.loss_multiplier)
    return tier unless shiny

    difficulty = (tier[:difficulty] + Fishing::SHINY_DIFFICULTY_BONUS).clamp(0, 100)
    return tier.merge(difficulty: difficulty, look: Fishing::SHINY_LOOK, shiny: true)
  end

  # Vérifie la canne et demande si le joueur veut pêcher
  # @param pool [Hash]
  # @return [Boolean]
  def fishing_ready?(pool)
    has_rod = pool.fetch(:require_rod, true) == false || $bag.has_item?(Fishing::ROD_ITEM)
    message(ext_text(Fishing::TEXT_FILE, Fishing::TEXT_SPOT)) if !has_rod || Fishing::SHOW_SPOT_TEXT_WITH_ROD
    return false unless has_rod

    return yes_no_choice(fishing_ask_text(pool))
  end

  # Question de départ, avec le coût en pas s'il y en a un
  # @param pool [Hash]
  # @return [String]
  def fishing_ask_text(pool)
    cost = fishing_step_cost(pool)
    return ext_text(Fishing::TEXT_FILE, Fishing::TEXT_ASK) unless cost > 0 && Fishing.dungeon_steps_active?
    return format(ext_text(Fishing::TEXT_FILE, Fishing::TEXT_ASK_WITH_TIME), time: DungeonTimer.format_cost(cost)) if DungeonTimer.active?

    return format(ext_text(Fishing::TEXT_FILE, Fishing::TEXT_ASK_WITH_STEPS), steps: cost)
  end

  # Sort la canne et coupe la musique
  def fishing_cast
    $game_system.bgm_memorize
    $game_system.bgs_memorize
    $game_system.bgm_fade(1)
    gp.enter_in_fishing_state
    fishing_wait(Fishing::ROD_ANIMATION_FRAMES)
  end

  # Range la canne et relance la musique
  def fishing_reel_in
    Fishing.stop_sounds(me: true)
    gp.leave_fishing_state
    fishing_wait(Fishing::ROD_ANIMATION_FRAMES)
    $game_system.bgm_restore
    $game_system.bgs_restore
  end

  # Attend la touche puis le ferrage
  # @return [Symbol] :cancelled (ligne remontée), :missed (ferrage trop tardif) ou :hooked
  def fishing_wait_for_bite
    rand(Fishing::BITE_DELAY).times do
      return :cancelled if fishing_trigger? || Input.trigger?(:B)

      Fiber.yield(false)
    end
    fishing_show_bite
    return :hooked unless Fishing::REACTION_FRAMES

    Fishing::REACTION_FRAMES.times do
      Fiber.yield(false)
      return :hooked if fishing_trigger?
    end
    return :missed
  end

  # Affiche le « ! » au-dessus du joueur
  def fishing_show_bite
    Fishing.play_se(Fishing::BITE_SE)
    gp.emotion(:exclamation, 0, gp.surfing? ? { oy_offset: 10 } : {})
  end

  # « Un Pokémon a mordu à l'hameçon ! » (se ferme tout seul)
  def fishing_bite_text
    return unless Fishing::SHOW_BITE_TEXT

    $scene.message_window.auto_skip = true
    message(ext_text(Fishing::TEXT_FILE, Fishing::TEXT_BITE))
  end

  # Joue le minijeu jusqu'à la fin de son animation
  # @param tier [Hash]
  # @return [Fishing::Minigame]
  def fishing_play(tier)
    minigame = Fishing::Minigame.new(tier)
    Fishing.current_minigame = minigame
    Fishing.play_se(Fishing::HOOK_SE)
    Fishing.play_se(Fishing::SHINY_SE) if minigame.shiny
    until minigame.done?
      minigame.update(fishing_holding?)
      fishing_minigame_sounds(minigame)
      Fiber.yield(false)
    end
    return minigame
  ensure
    Fishing.current_minigame = nil
  end

  # @param minigame [Fishing::Minigame]
  def fishing_minigame_sounds(minigame)
    Fishing.play_se(Fishing::BOUNCE_SE) if minigame.bounced?
    return unless minigame.finished? && minigame.state_frame == 0

    Fishing.stop_sounds
    if minigame.perfect? && Fishing::PERFECT_ME
      Audio.me_play(Fishing::PERFECT_ME)
    else
      Fishing.play_se(minigame.success? ? Fishing::CATCH_SE : Fishing::ESCAPE_SE)
    end
  end

  # Combat ou message de fin, rangement de la canne et coût en pas (seulement si ferré)
  # @param pool [Hash]
  # @param tier [Hash, nil]
  # @param outcome [Symbol]
  # @param minigame [Fishing::Minigame, nil]
  def fishing_conclude(pool, tier, outcome, minigame)
    success = outcome == :hooked && minigame.success?
    if outcome == :cancelled
      # Rien n'a mordu
    elsif !pool.fetch(:battle, true)
      text = success ? pool[:success_text] : pool[:fail_text]
      message(ext_text(*text)) if text
    elsif success
      fishing_battle(tier, minigame)
    else
      message(ext_text(*Fishing::ESCAPED_TEXT))
    end
    fishing_reel_in
    return if outcome == :cancelled

    defer_dungeon_steps(fishing_step_cost(pool)) if outcome == :hooked
    if pool.fetch(:consume_spot, false) && @event_id > 0
      delete_this_event_forever
    elsif outcome == :hooked
      fishing_scare_spot(pool)
    end
  end

  # Tire la fuite des Pokémon du spot : message puis « Erase Event » (le spot revient au
  # rechargement de la map). Ignoré si le joueur a changé de map entre-temps (K.O. au combat).
  # @param pool [Hash]
  def fishing_scare_spot(pool)
    return unless @event_id > 0 && $game_map.map_id == @fishing_map_id
    return unless (event = $game_map.events[@event_id])
    return unless rand(100) < pool.fetch(:flee_chance, Fishing::SPOT_FLEE_CHANCE)

    message(ext_text(Fishing::TEXT_FILE, Fishing::TEXT_SPOT_FLED))
    event.erase
  end

  # @param pool [Hash]
  # @return [Integer] pas coûtés par une pêche (poignée comprise)
  def fishing_step_cost(pool)
    return [pool.fetch(:step_cost, Fishing::STEP_COST) - Fishing::Upgrades.step_reduction, 0].max
  end

  # Lance le combat du palier (shiny et prise parfaite appliqués par Fishing::Rewards)
  # @param tier [Hash]
  # @param minigame [Fishing::Minigame]
  def fishing_battle(tier, minigame)
    group = Fishing::Encounters.group(tier)
    return log_error("Aucune rencontre de pêche pour le palier #{tier.inspect}") unless group

    Fishing.stop_sounds(me: true)
    transition = $game_variables[Yuki::Var::TrainerTransitionType]
    $game_variables[Yuki::Var::TrainerTransitionType] = Fishing::BATTLE_TRANSITION
    Fishing::Rewards.prepare_battle(shiny: minigame.shiny, perfect: minigame.perfect?)
    $wild_battle.trigger_battle_by_group(group)
    launch_common_event(Fishing::WILD_BATTLE_COMMON_EVENT)
    Fiber.yield(true) # le common event (donc le combat) se joue avant de revenir ici
    Fishing::Rewards.clear
    $game_variables[Yuki::Var::TrainerTransitionType] = transition
  end

  # @param frames [Integer]
  def fishing_wait(frames)
    frames.times { Fiber.yield(false) }
  end

  # @return [Boolean] le bouton de pêche est maintenu
  def fishing_holding?
    return Input.press?(:A) || (Fishing::MOUSE_ENABLED && Mouse.press?(:LEFT))
  end

  # @return [Boolean] le bouton de pêche vient d'être pressé
  def fishing_trigger?
    return Input.trigger?(:A) || (Fishing::MOUSE_ENABLED && Mouse.trigger?(:LEFT))
  end
end
