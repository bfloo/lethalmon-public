class Interpreter
  # Launches the Primal Groudon boss fight.
  #
  # Groudon is Primal from the very first turn — form: 30, not form: 1: this project's Studio data
  # puts Primal Groudon at form 30 (Kyogre's Primal is at the same non-vanilla index), form 1 doesn't
  # exist for this species. No Red Orb needed since the form is forced directly.
  #
  # On the 2nd break (3 bars left), three things land together: the moveset+nature respec (2nd
  # build), a permanent Fire Spin-strength ring of fire on the player's side (PermanentTrapRegistry,
  # see 999 Misc Plugin Fixes/1 SOS Battle/050 PermanentTrapEffect.rb — the same tool Kyogre/Zygarde's
  # sand_trap_boss already uses, just with :fire_spin instead of :sand_tomb), and Charizard's call.
  # Like the other boss fights, everything is registered fresh on every launch since this script
  # (folder "7") loads before the registries it uses (folder "999").
  def start_groudon_fight
    level = highest_level

    Interpreter.register_groudon_reinforcements(level)
    Battle::Effects::Boss::RespecRegistry.register(
      :groudon_second_build, at_bars_remaining: 3,
      nature: 14, stats: [31, 31, 31, 31, 31, 31], bonus: [252, 252, 252, 252, 252, 252],
      moves: %i[rock_slide precipice_blades solar_beam heat_wave]
    )
    Battle::Effects::Boss::PermanentTrapRegistry.register(:groudon_fire_trap, at_bars_remaining: 3, move: :fire_spin, announce: 80)

    pokemon = PFM::Pokemon.generate_from_hash(
      id: :groudon, form: 30, level: level,
      ability: :desolate_land,
      moves: %i[ancient_power fire_punch precipice_blades solar_beam],
      stats: [31, 31, 31, 31, 31, 31], bonus: [252, 252, 252, 252, 252, 252], nature: 16,
      boss: true, nb_bars_hp: 5, boss_aura: :ground,
      boss_effects: %i[
        status_clear_boss
        stat_reset_boss
        last_stand_surge_boss
        groudon_calls_lilligant
        groudon_second_build
        groudon_fire_trap
        groudon_calls_charizard
        groudon_calls_hawlucha
      ]
    )

    call_battle_boss(pokemon)
  end

  # Forced SOS calls: 1st break (4 bars left) Lilligant-Hisui, 2nd break (3 bars left, alongside the
  # respec and the fire trap) Charizard, 3rd break (2 bars left) Hawlucha.
  # @note Class method so its blocks close over the class, not over a per-battle Interpreter instance
  #   that SOSBattles::BossCallRegistry would otherwise keep alive for the rest of the process.
  # @param level [Integer]
  def self.register_groudon_reinforcements(level)
    SOSBattles::BossCallRegistry.register(:groudon_calls_lilligant, at_bars_remaining: 4) do
      PFM::Pokemon.generate_from_hash(
        id: :lilligant, form: 1, level: level, gender: 2,
        ability: :chlorophyll, moves: %i[sleep_powder brick_break seed_bomb victory_dance],
        stats: [31, 31, 31, 31, 31, 31], bonus: [4, 252, 0, 252, 0, 0], nature: 3, item: :zoom_lens
      )
    end

    SOSBattles::BossCallRegistry.register(:groudon_calls_charizard, at_bars_remaining: 3) do
      PFM::Pokemon.generate_from_hash(
        id: :charizard, level: level,
        ability: :solar_power, moves: %i[heat_wave air_slash dragon_pulse solar_beam],
        stats: [31, 0, 31, 31, 31, 31], bonus: [0, 0, 0, 252, 252, 4], nature: 10, item: :flame_plate
      )
    end

    SOSBattles::BossCallRegistry.register(:groudon_calls_hawlucha, at_bars_remaining: 2) do
      PFM::Pokemon.generate_from_hash(
        id: :hawlucha, level: level,
        ability: :unburden, moves: %i[coaching acrobatics brick_break poison_jab],
        stats: [31, 31, 31, 31, 31, 31], bonus: [4, 252, 0, 252, 0, 0], nature: 3, item: :flying_gem
      )
    end
  end
end
