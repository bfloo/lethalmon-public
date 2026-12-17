module PFM
  class GameState
    # État du cycle jour/nuit de donjon (sauvegardé)
    # @return [Hash] { active:, minutes:, saved: }
    def dungeon_day_cycle
      @dungeon_day_cycle ||= { active: false, minutes: nil, saved: nil }
    end
  end
end

# Cycle jour/nuit accéléré d'un donjon à timer (réglage day_cycle: de DungeonSpawns.register).
# L'horloge PSDK reste figée (switch TJN_NoTime ON) : c'est ce module qui avance l'heure (vars 10 à 12) et
# applique la teinte. Switches et variables TJN sont remis dans leur état d'avant à la fin du cycle.
module DungeonDayCycle
  # Teinte de chaque heure (0 h à 23 h), interpolée minute par minute (tons PSDK « default » lissés)
  TONES = [
    Tone.new(-80, -80, -15, 0), # 0
    Tone.new(-82, -82, -15, 0), # 1
    Tone.new(-85, -85, -18, 0), # 2
    Tone.new(-82, -82, -18, 0), # 3
    Tone.new(-75, -75, -15, 0), # 4
    Tone.new(-50, -55, -20, 0), # 5
    Tone.new(-15, -35, -30, 0), # 6
    Tone.new(17, -17, -34, 0), # 7 aube
    Tone.new(10, -8, -22, 0), # 8
    Tone.new(5, -3, -12, 0), # 9
    Tone.new(0, 0, -5, 0), # 10
    Tone.new(0, 0, 0, 0), # 11
    Tone.new(0, 0, 0, 0), # 12
    Tone.new(0, 0, 0, 0), # 13
    Tone.new(0, 0, 0, 0), # 14
    Tone.new(0, 0, 0, 0), # 15
    Tone.new(0, 0, 0, 0), # 16
    Tone.new(0, -10, -15, 0), # 17
    Tone.new(-10, -35, -30, 0), # 18
    Tone.new(-17, -51, -34, 0), # 19 soir
    Tone.new(-40, -60, -30, 0), # 20
    Tone.new(-60, -70, -25, 0), # 21
    Tone.new(-85, -85, -20, 0), # 22 nuit
    Tone.new(-82, -82, -17, 0) # 23
  ]
  # Switches TJN pris en main pendant le cycle
  SWITCHES = [Yuki::Sw::TJN_RealTime, Yuki::Sw::TJN_NoTime, Yuki::Sw::TJN_Enabled, Yuki::Sw::TJN_DayTime,
              Yuki::Sw::TJN_NightTime, Yuki::Sw::TJN_MorningTime, Yuki::Sw::TJN_SunsetTime]
  # Variables TJN prises en main pendant le cycle
  VARIABLES = [Yuki::Var::TJN_Hour, Yuki::Var::TJN_Min, Yuki::Var::TJN_Sec, Yuki::Var::TJN_Tone]
  # Minutes de jeu dans une journée
  MINUTES_PER_DAY = 1440
  # Moments of the day => $game_variables[Yuki::Var::TJN_Tone]
  MOMENTS = { morning: 2, day: 3, evening: 1, night: 0 }
  # Index of the start of each moment in the PSDK time set ([night, evening, day, morning])
  MOMENT_TIME_SET_INDEX = { night: 0, evening: 1, day: 2, morning: 3 }
  # Name of each moment (lines of Data/Text/Dialogs/51.csv)
  MOMENT_TEXTS = { morning: 49, day: 50, evening: 51, night: 52 }

  module_function

  # Get the current moment of the cycle
  # @return [Symbol, nil] :morning, :day, :evening or :night, nil if the cycle isn't running
  def moment
    return nil unless running?

    return MOMENTS.key($game_variables[Yuki::Var::TJN_Tone])
  end

  # @param key [Symbol] moment
  # @return [String]
  def moment_name(key)
    return ext_text(DungeonSpawns::TEXT_FILE, MOMENT_TEXTS[key])
  end

  # @param key [Symbol] moment
  # @return [Integer] hour at which the moment starts
  def moment_start_hour(key)
    return Yuki::TJN.send(:current_time_set)[MOMENT_TIME_SET_INDEX[key]]
  end

  # @return [Hash]
  def state
    return PFM.game_state.dungeon_day_cycle
  end

  # @return [Boolean] le cycle a la main sur l'heure du jeu
  def running?
    game_state = PFM.game_state
    return false unless game_state

    return game_state.dungeon_day_cycle[:active] == true
  end

  # Démarre le cycle avec le timer de donjon, sur une map qui a un day_cycle ; l'arrête sinon.
  # L'heure repart de start_hour à chaque nouveau timer, mais pas après un aller-retour sur une autre map.
  def tick
    game_state = PFM.game_state
    return unless game_state && $game_map

    timer = DungeonTimer.active? && !game_state.is_dungeon_finished
    cycle = timer && DungeonSpawns::REGISTRY[$game_map.map_id]&.[](:day_cycle)
    if cycle && !running?
      start(cycle)
    elsif !cycle && running?
      stop
    end
    game_state.dungeon_day_cycle[:minutes] = nil unless timer
    return unless cycle && DungeonTimer.ticking_scene?

    advance(DungeonTimer.frame_delta * MINUTES_PER_DAY / cycle[:day_length])
  end

  # @param cycle [Hash] réglage day_cycle
  def start(cycle)
    state[:saved] = { switches: SWITCHES.to_h { |id| [id, $game_switches[id]] },
                      variables: VARIABLES.to_h { |id| [id, $game_variables[id]] } }
    state[:active] = true
    state[:minutes] ||= (cycle[:start_hour] * 60 + cycle[:start_minute]).to_f % MINUTES_PER_DAY
    $game_switches[Yuki::Sw::TJN_RealTime] = false
    $game_switches[Yuki::Sw::TJN_NoTime] = true
    $game_switches[Yuki::Sw::TJN_Enabled] = true
    write_time
    Yuki::TJN.force_update_tone
  end

  # Rend la main à l'heure du jeu : switches et variables TJN d'avant le cycle
  def stop
    saved = state[:saved] || {}
    saved.fetch(:switches, {}).each { |id, value| $game_switches[id] = value }
    saved.fetch(:variables, {}).each { |id, value| $game_variables[id] = value }
    state[:active] = false
    state[:saved] = nil
    if $game_switches[Yuki::Sw::TJN_Enabled]
      Yuki::TJN.force_update_tone
    else
      Yuki::TJN.send(:change_tone_to_neutral)
    end
    $game_map.need_refresh = true
  end

  # @param minutes [Float] minutes de jeu écoulées
  def advance(minutes)
    before = state[:minutes].floor
    state[:minutes] = (state[:minutes] + minutes) % MINUTES_PER_DAY
    return if state[:minutes].floor == before

    hour = $game_variables[Yuki::Var::TJN_Hour]
    write_time
    apply_tone(hour != $game_variables[Yuki::Var::TJN_Hour])
  end

  # Heure du cycle dans les variables 10 (heure), 11 (minute) et 12 (seconde)
  def write_time
    minutes = state[:minutes]
    $game_variables[Yuki::Var::TJN_Hour] = (minutes / 60).floor % 24
    $game_variables[Yuki::Var::TJN_Min] = minutes.floor % 60
    $game_variables[Yuki::Var::TJN_Sec] = ((minutes % 1) * 60).floor
  end

  # Teinte de l'heure et switches/variable de moment (TJN_Tone), même en intérieur (Env_CanFly OFF)
  # @param hour_changed [Boolean] rafraîchir les events et prévenir les procs :on_hour_update
  def apply_tone(hour_changed)
    moment = $game_variables[Yuki::Var::TJN_Tone]
    Yuki::TJN.send(:update_tone_internal, true)
    return unless hour_changed || moment != $game_variables[Yuki::Var::TJN_Tone]

    $game_map.need_refresh = true
    Scheduler.start(:on_hour_update, $scene.class)
  end

  # Change l'heure du cycle (console : DungeonDayCycle.set_time(20) pour passer à la nuit)
  # @param hour [Integer]
  # @param minute [Integer]
  def set_time(hour, minute = 0)
    return log_error('DungeonDayCycle.set_time : aucun cycle en cours') unless running?

    state[:minutes] = (hour * 60 + minute).to_f % MINUTES_PER_DAY
    write_time
    Yuki::TJN.force_update_tone
  end
end

Scheduler.add_proc(:on_update, :any, 'DungeonDayCycle tick', 0) { DungeonDayCycle.tick }

# Pendant le cycle, la teinte vient du cycle (TONES) et s'applique même en intérieur ou par beau temps
module DungeonDayCycleTJN
  private

  def update_tone
    return super unless DungeonDayCycle.running?

    DungeonDayCycle.apply_tone(true)
  ensure
    @forced = false
  end

  def current_tone_set
    return DungeonDayCycle.running? ? DungeonDayCycle::TONES : super
  end
end

Yuki::TJN.singleton_class.prepend(DungeonDayCycleTJN)
