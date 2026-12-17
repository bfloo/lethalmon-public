module PFM
  class GameState
    # État du timer de donjon (sauvegardé)
    # @return [Hash] { active:, elapsed:, bonus: }
    def dungeon_timer
      @dungeon_timer ||= { active: false, elapsed: 0.0, bonus: 0.0 }
    end
  end
end

module DungeonTimer
  module_function

  @ending = false

  # @return [Hash]
  def state
    return PFM.game_state.dungeon_timer
  end

  # Démarre le timer (refusé hors exploration)
  def start
    if PFM.game_state.is_dungeon_finished
      log_error('start_dungeon_timer ignoré : aucune exploration en cours (le common event « Lancement donjon » a-t-il été appelé ?)')
      return
    end

    state[:active] = true
    state[:elapsed] = 0.0
    state[:bonus] = 0.0
  end

  # Arrête le timer
  def stop
    state[:active] = false
  end

  # @return [Boolean] le timer tourne
  def active?
    game_state = PFM.game_state
    return false unless game_state

    return game_state.dungeon_timer[:active] == true
  end

  # @return [Float] durée totale en secondes (var 996 convertie + bonus)
  def budget
    return $game_variables[996] * SECONDS_PER_STEP.to_f + state[:bonus].to_f
  end

  # @return [Float] secondes restantes
  def remaining
    return [budget - state[:elapsed], 0.0].max
  end

  # @return [Integer] secondes restantes, arrondies au-dessus
  def remaining_seconds
    return remaining.ceil
  end

  # @return [Boolean] le timer tourne et il est à 0
  def expired?
    return active? && remaining <= 0
  end

  # @return [Boolean] une exploration est en cours : le timer tourne, pas encore à 0, exploration non conclue
  def running?
    return active? && !expired? && !PFM.game_state.is_dungeon_finished
  end

  # @param count [Integer] nombre de pas
  # @return [Integer] durée équivalente en secondes
  def steps_to_seconds(count)
    return count * SECONDS_PER_STEP
  end

  # Facture un coût en pas, converti en temps
  # @param count [Integer]
  def charge_steps(count)
    consume(steps_to_seconds(count))
  end

  # Ajoute du temps (négatif pour en retirer)
  # @param seconds [Numeric]
  def add_time(seconds)
    state[:bonus] = state[:bonus].to_f + seconds
    consume(0)
  end

  # Consomme du temps, sans dépasser le budget
  # @param seconds [Numeric]
  def consume(seconds)
    state[:elapsed] = (state[:elapsed] + seconds).clamp(0.0, [budget, 0.0].max)
  end

  # @param seconds [Integer]
  # @return [String] "MM:SS"
  def format_time(seconds)
    return format('%<min>02d:%<sec>02d', min: seconds / 60, sec: seconds % 60)
  end

  # @param count [Integer] nombre de pas
  # @return [String] "1 min 15", "1 min" ou "15 s" (formats traduits : Data/Text/Dialogs/150005.csv, 11 à 13)
  def format_cost(count)
    seconds = steps_to_seconds(count)
    minutes, seconds = seconds.divmod(60)
    return format(ext_text(150_005, 11), sec: seconds) if minutes == 0
    return format(ext_text(150_005, 12), min: minutes) if seconds == 0

    return format(ext_text(150_005, 13), min: minutes, sec: seconds)
  end

  # Écoulement du timer (chaque Graphics.update, en pause hors map et combat)
  def tick
    delta = frame_delta
    return unless active?
    return stop if PFM.game_state.is_dungeon_finished
    return unless ticking_scene?

    consume(delta * speed_factor)
  end

  # Temps réel depuis le précédent on_update, plafonné à MAX_FRAME_DELTA (même valeur pour tous les appels
  # d'une frame). Graphics.delta ne suffit pas : sur un écran à plus de 60 Hz, l'équilibreur de FPS saute
  # l'on_update de certaines frames, et leur temps serait perdu.
  # @return [Float]
  def frame_delta
    now = Graphics.current_time
    unless now.equal?(@delta_reference)
      @frame_delta = @delta_reference ? (now - @delta_reference).clamp(0.0, MAX_FRAME_DELTA) : 0.0
      @delta_reference = now
    end
    return @frame_delta
  end

  # @return [Boolean]
  def ticking_scene?
    return $scene.is_a?(Scene_Map) || $scene.is_a?(Battle::Scene)
  end

  # @return [Float] vitesse du timer (upgrade « pas sautés »)
  def speed_factor
    return 1.0 unless $game_switches[Yuki::Sw::Skip_Steps_Upgrade]

    index = $game_variables[Yuki::Var::Badge_Count].to_i.clamp(0, SKIP_STEPS_SLOWDOWN.size - 1)
    return 1.0 - SKIP_STEPS_SLOWDOWN[index] / 100.0
  end

  # Conclut l'exploration quand le timer est à 0 et que le joueur est inactif
  def update_end
    return unless expired?
    return if @ending # le message de handle_end_dungeon relance Scene_Map#update
    return unless player_idle?

    begin
      @ending = true
      if $bag.has_item?(:extension_dexplo) && !$game_switches[EXTENDER_USED_SWITCH]
        $game_temp.common_event_id = Game_CommonEvent::EXTENDER
      else
        PFM.game_state.handle_end_dungeon
        stop
      end
    ensure
      @ending = false
    end
  end

  # @return [Boolean] aucun event, message, déplacement ni transfert en cours
  def player_idle?
    return false unless $scene.is_a?(Scene_Map)
    return false if PFM.game_state.cant_process_event_tasks?
    return false if $game_temp.common_event_id.to_i != 0
    return false if $game_temp.player_transferring
    return false if $game_player.moving?

    return true
  end
end

Scheduler.add_proc(:on_update, :any, 'DungeonTimer tick', 0) { DungeonTimer.tick }

module DungeonTimerSceneMap
  def update_map_logic
    super
    DungeonTimer.update_end
  end
end

Scene_Map.prepend(DungeonTimerSceneMap)
