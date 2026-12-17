module Battle
  module Effects
    class Boss
      # Kyogre-specific: makes Primordial Sea immune to being overridden by a Desolate Land or Delta
      # Stream user entering the field, the only two ways the games let another primal weather
      # replace it. Reuses Hardrain's own "the heavy rain doesn't seem to be affected" text (18/277).
      class UnyieldingPrimordialSea < Boss
        def on_weather_prevention(handler, weather_type, last_weather)
          return unless last_weather == :hardrain && weather_type != :hardrain
          return unless @target.has_ability?(:primordial_sea)

          handler.prevent_change do
            handler.scene.display_message_and_wait(parse_text(18, 277))
          end
        end
      end

      register(:unyielding_primordial_sea_boss, UnyieldingPrimordialSea)
    end
  end
end

class Interpreter
  # Launches the Primal Kyogre boss fight.
  #
  # Primordial Sea is set from the very first turn (Primal form, ability forced) and cannot be
  # overridden by a Desolate Land/Delta Stream user entering the field (:unyielding_primordial_sea_boss,
  # defined above). Kyogre's level tracks the player's strongest Pokémon, and every bar-break reaction
  # is registered fresh on every launch — this script (folder "7") loads before the SOSBattles/boss
  # registries it uses (folder "999"), so they can only be called at runtime, not at load time.
  # register_kyogre_reinforcements is a class method precisely so its blocks close over the class, not
  # over a one-battle Interpreter instance that SOSBattles::BossCallRegistry would otherwise keep alive
  # for the rest of the process. boss_flare: true brings back the full aura entrance flare
  # (charge/impact/camera-zoom/message) for this fight specifically, see
  # 999 Misc Plugin Fixes/004 Boss Aura Skip Flare.rb.
  def start_kyogre_fight
    level = highest_level

    Interpreter.register_kyogre_reinforcements(level)
    # 2nd break (3 bars left): trades the opening calm-mind/protect stall set for a full attack line-up.
    Battle::Effects::Boss::MovesetSwapRegistry.register(:kyogre_phase2_moveset, at_bars_remaining: 3,
                                                          moves: %i[water_spout thunder earthquake ice_beam])

    pokemon = PFM::Pokemon.generate_from_hash(
      id: :kyogre, form: 30, level: level,
      ability: :primordial_sea,
      moves: %i[origin_pulse ice_beam calm_mind thunder],
      stats: [31, 31, 31, 31, 31, 31], bonus: [252, 252, 252, 252, 252, 252], nature: 10,
      boss: true, nb_bars_hp: 5, boss_aura: :water, boss_flare: true,
      boss_effects: %i[
        unyielding_primordial_sea_boss
        status_clear_boss
        stat_reset_boss
        last_stand_surge_boss
        kyogre_calls_azumarill
        kyogre_calls_manaphy
        kyogre_calls_dracovish
        kyogre_phase2_moveset
      ]
    )

    call_battle_boss(pokemon)
  end

  # Forced SOS calls: 1st break (4 bars left) Azumarill, 2nd break (3 bars left) Lumineon,
  # 3rd break (2 bars left) Dracovish. Azumarill's hash fills in most of generate_from_hash's
  # important entries (nickname, ability, moves, stats, EVs, nature, item, gender, no_shiny) as a
  # demonstration of how fully configurable a forced reinforcement can be.
  # @note Class method so its blocks close over the class, not over a per-event Interpreter instance
  #   that SOSBattles::BossCallRegistry would otherwise keep alive for the rest of the process.
  # @param level [Integer]
  def self.register_kyogre_reinforcements(level)
    SOSBattles::BossCallRegistry.register(:kyogre_calls_azumarill, at_bars_remaining: 4) do
      PFM::Pokemon.generate_from_hash(
        id: :azumarill, level: level,
        ability: :sap_sipper, moves: %i[aqua_jet play_rough belly_drum superpower],
        stats: [15, 15, 15, 15, 15, 15], bonus: [252, 252, 0, 0, 0, 4], item: :sitrus_berry,
        gender: 2, no_shiny: true
      )
    end

    SOSBattles::BossCallRegistry.register(:kyogre_calls_manaphy, at_bars_remaining: 3) do
      PFM::Pokemon.generate_from_hash(
        id: :manaphy, level: level,
        ability: :hydration, moves: %i[energy_ball ice_beam tail_glow dazzling_gleam],
        stats: [15, 15, 15, 15, 15, 15], bonus: [4, 0, 0, 252, 252, 0], nature: 10, item: :mental_herb
      )
    end

    SOSBattles::BossCallRegistry.register(:kyogre_calls_dracovish, at_bars_remaining: 2) do
      PFM::Pokemon.generate_from_hash(
        id: :dracovish, level: level,
        ability: :strong_jaw, moves: %i[fishious_rend outrage stomping_tantrum psychic_fangs],
        stats: [15, 15, 15, 15, 15, 15], bonus: [4, 252, 0, 252, 0, 0], nature: 3, item: :choice_scarf
      )
    end
  end
end
