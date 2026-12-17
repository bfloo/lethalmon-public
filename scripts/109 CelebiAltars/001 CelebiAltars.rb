module PFM
  class GameState
    # State of the Celebi altars
    # @return [Hash] { lit:, summoned:, unlocked:, outcome: }
    def celebi_altars
      @celebi_altars ||= { lit: [], summoned: false, unlocked: false, outcome: nil }
    end
  end
end

# Four altars, one per moment of the day, light up when touched during their moment. Once all lit during the same
# exploration, Celebi appears on the great altar. Beaten or caught, the altars then change the moment of the day.
# The altars are RMXP events found by their name (EVENT_NAME_PATTERN): this module drives their opacity and answers
# their Call Scripts.
module CelebiAltars
  module_function

  # @return [Hash]
  def state
    return PFM.game_state.celebi_altars
  end

  # @return [Array<Symbol>] moments having an altar
  def moments
    return DungeonDayCycle::MOMENTS.keys
  end

  # Tell if Celebi was beaten or caught (the altars change the moment of the day)
  # @return [Boolean]
  def unlocked?
    return state[:unlocked] || $bag.has_item?(ORB_ITEM)
  end

  # Update the altars (each frame of the map)
  def update
    reset_run unless DungeonTimer.active?
    sync_map
    return if @altar_events.empty? && !@center_event

    unlocked = unlocked?
    moment = DungeonDayCycle.moment
    @altar_events.each { |key, event| update_altar(key, event, moment, unlocked) }
    update_center(unlocked)
  end

  # Turn the altars off and send Celebi away (end of the exploration or of the battle)
  def reset_run
    return if state[:lit].empty? && !state[:summoned]

    state[:lit] = []
    state[:summoned] = false
  end

  # Find the altar events when $game_map.events changes (map change, loading)
  def sync_map
    events = $game_map.events
    return if @events.equal?(events)

    @events = events
    @apparitions = {}
    @altar_events = {}
    @center_event = nil
    events.each_value do |event|
      key = event_key(event)
      next unless key
      next @center_event = event if key == :center

      @altar_events[key] = event
    end
  end

  # @param event [Game_Event]
  # @return [Symbol, nil] moment of the altar, :center for the great altar
  def event_key(event)
    match = EVENT_NAME_PATTERN.match(event.event.name)
    return match && match[1].to_sym
  end

  # Update the glow of an altar, or Celebi appearing on it
  # @param key [Symbol] moment of the altar
  # @param event [Game_Event]
  # @param moment [Symbol, nil] current moment
  # @param unlocked [Boolean]
  def update_altar(key, event, moment, unlocked)
    return update_apparition(key, event) if @apparitions.key?(key)

    event.opacity = altar_opacity(key, moment, unlocked)
  end

  # @return [Integer]
  def altar_opacity(key, moment, unlocked)
    return UNLOCKED_GLOW_OPACITY if unlocked
    return 255 if state[:lit].include?(key)
    return 0 unless moment == key && DungeonTimer.running?

    low, high, period = PULSE
    wave = (1 - Math.cos(2 * Math::PI * Graphics.frame_count / period)) / 2
    return (low + (high - low) * wave).round
  end

  # Fade Celebi in and out on the altar, then restore the graphic of the event
  def update_apparition(key, event)
    fade_in, hold, fade_out = APPARITION_FRAMES
    apparition = @apparitions[key]
    frame = apparition[0] += 1
    if frame <= fade_in
      event.opacity = 255 * frame / fade_in
    elsif frame <= fade_in + hold
      event.opacity = 255
    elsif frame <= fade_in + hold + fade_out
      event.opacity = 255 * (fade_in + hold + fade_out - frame) / fade_out
    else
      @apparitions.delete(key)
      event.set_appearance(apparition[1])
      event.opacity = 0
    end
  end

  # Fade Celebi in on the great altar when it's summoned, out otherwise
  def update_center(unlocked)
    event = @center_event
    return unless event

    target = state[:summoned] && !unlocked ? 255 : 0
    step = (255.0 / CENTER_FADE_FRAMES).ceil
    event.opacity = target > event.opacity ? [event.opacity + step, target].min : [event.opacity - step, target].max
  end

  # Interaction with an altar
  # @param interpreter [Interpreter]
  # @param event_id [Integer]
  def use_altar(interpreter, event_id)
    sync_map
    event = $game_map.events[event_id]
    key = event && event_key(event)
    return log_error("CelebiAltars: event #{event_id} isn't named CelebiAltar_<moment>") unless moments.include?(key)
    return shift_moment(interpreter, key) if unlocked?
    return interpreter.message(text(TEXT_ALL_LIT)) if state[:summoned]
    return interpreter.message(text(TEXT_ALREADY_LIT)) if state[:lit].include?(key)
    return interpreter.message(text(TEXT_INSCRIPTIONS[key])) unless DungeonTimer.running? && DungeonDayCycle.moment == key

    light(key)
    interpreter.message(format(text(TEXT_LIT), count: state[:lit].size, total: moments.size))
    return unless state[:lit].size == moments.size

    state[:summoned] = true
    interpreter.message(text(TEXT_ALL_LIT))
  end

  # Light an altar up, Celebi appears on it for a moment
  # @param key [Symbol]
  def light(key)
    event = @altar_events[key]
    state[:lit] << key
    @apparitions[key] = [0, event.character_name]
    event.set_appearance(CELEBI_CHARSET)
    event.opacity = 0
    play_effects
  end

  # Switch to the moment of the altar (once Celebi is beaten or caught)
  # @param interpreter [Interpreter]
  # @param key [Symbol]
  def shift_moment(interpreter, key)
    return interpreter.message(text(TEXT_INSCRIPTIONS[key])) unless DungeonDayCycle.running?

    return interpreter.message(text(TEXT_SAME_MOMENT[key])) if DungeonDayCycle.moment == key
    return unless interpreter.yes_no_choice(text(TEXT_SHIFT_ASK[key]))

    DungeonDayCycle.set_time(DungeonDayCycle.moment_start_hour(key))
    play_effects
  end

  def play_effects
    Audio.se_play("audio/se/#{LIGHT_SE}")
    $game_screen.start_flash(FLASH_COLOR, FLASH_FRAMES)
  end

  # Interaction with the great altar
  # @param interpreter [Interpreter]
  # @return [Boolean] if the battle can start
  def use_center(interpreter)
    if unlocked?
      interpreter.message(text(TEXT_CENTER_CALM))
    elsif !state[:summoned] || !DungeonTimer.running?
      interpreter.message(text(TEXT_CENTER_HINT))
    else
      return $scene.is_a?(Scene_Map)
    end
    return false
  end

  # Store the outcome of the Celebi battle, turn the altars off and unlock them if Celebi was beaten or caught
  # @param logic [Battle::Logic]
  def resolve_battle(logic)
    return unless logic.battle_info.battle_id == BATTLE_ID

    reset_run
    state[:outcome] = battle_outcome(logic)
    state[:unlocked] = true if %i[ko caught].include?(state[:outcome])
  end

  # @param logic [Battle::Logic]
  # @return [Symbol] :caught, :ko, :fled (timer at 0) or :lost
  def battle_outcome(logic)
    return :caught if logic.battle_info.caught_pokemon

    case logic.battle_result
    when 0 then return :ko
    when 1, 3 then return :fled
    else return :lost
    end
  end

  # Forget the outcome of the last battle
  def clear_outcome
    state[:outcome] = nil
  end

  # Tell if the battle that just happened on the great altar ended this way
  # @param outcome [Symbol] :ko, :caught, :fled or :lost
  # @return [Boolean]
  def outcome?(outcome)
    return state[:outcome] == outcome
  end

  # @param line [Integer]
  # @return [String]
  def text(line)
    return ext_text(TEXT_FILE, line)
  end

  # Light all the altars up (debug console)
  def debug_light_all
    state[:lit] = moments.dup
    state[:summoned] = true
  end

  # Forget that Celebi was beaten or caught, the orb in the bag still unlocks the altars (debug console)
  def debug_relock
    state[:unlocked] = false
  end

  # Report of the altars (debug console: p CelebiAltars.debug_report)
  # @return [Hash]
  def debug_report
    sync_map
    return {
      map: $game_map.map_id,
      altars: @altar_events.transform_values { |event| [event.id, event.x, event.y] },
      center: @center_event && [@center_event.id, @center_event.x, @center_event.y],
      moment: DungeonDayCycle.moment,
      running: DungeonTimer.running?,
      state: state,
      unlocked: unlocked?
    }
  end
end

module CelebiAltarsSceneMap
  def update_map_logic
    super
    CelebiAltars.update
  end
end

Scene_Map.prepend(CelebiAltarsSceneMap)
