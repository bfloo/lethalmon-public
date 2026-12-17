module Battle
  module Effects
    class Boss
      # 2nd break (3 bars left): the item swap (Salac Berry -> Power Herb) — the one thing
      # RespecRegistry (used for the nature/moveset half of this same build change, registered
      # alongside this symbol in boss_effects: below) has no slot for. Routed through the real
      # ItemChangeHandler (not a raw ivar write) so on_pre_item_change/on_post_item_change still
      # fire normally for whatever else is listening.
      class NecrozmaDawnWingsExtras < Boss
        def on_bar_break(handler, target, skill)
          return unless bar_threshold_crossed?(target, 3)

          mark_triggered!
          handler.logic.item_change_handler.change_item(:power_herb, true, @target)
        end
      end

      register(:necrozma_dawn_wings_extras_boss, NecrozmaDawnWingsExtras)

      # Last bar: the item swap (-> Ultranecrozium Z) and the BGM swap. Form/nature/moveset are
      # FormChangeRegistry/RespecRegistry's job, registered alongside this symbol below.
      class NecrozmaUltraExtras < Boss
        def on_bar_break(handler, target, skill)
          return unless bar_threshold_crossed?(target, 1)

          mark_triggered!
          handler.logic.item_change_handler.change_item(:ultranecrozium_z, true, @target)
          # Same one-shot BGM swap the gym leaders' "last Pokémon standing" scripted battle events use
          # (ex: Data/Events/Battle/00006 Erika.rb, 00040 Koga.rb) — Audio.bgm_play directly, not
          # battle_info.battle_bgm (that only controls what plays back at battle *start*).
          Audio.bgm_play('audio/bgm/USUM - Ultra Necrozma Battle', 100, 100)
        end
      end

      register(:necrozma_ultra_extras_boss, NecrozmaUltraExtras)
    end
  end
end

class Interpreter
  # Launches the Necrozma boss fight.
  #
  # Three forms across the fight's 5 bars: Dusk-Mane (form: 1) from the start, Dawn-Wings (form: 2)
  # from the break that leaves 3 bars, Ultra Necrozma (form: 30) from the break that leaves the last
  # bar. Form and nature/moveset changes at each break go through the same FormChangeRegistry/
  # RespecRegistry every other boss (Zygarde, Groudon, Giratina) already uses; only the item swap
  # (and, for Ultra, the BGM swap) need the two small NecrozmaDawnWingsExtras/NecrozmaUltraExtras
  # effects above, registered alongside them.
  # Like the other legendaries, everything is registered fresh on every launch since this script
  # (folder "7") loads before the registries it uses (folder "999").
  def start_necrozma_fight
    level = highest_level

    Interpreter.register_necrozma_reinforcements(level)
    Battle::Effects::Boss::FormChangeRegistry.register(:necrozma_dawn_wings_form, at_bars_remaining: 3, form: 2)
    Battle::Effects::Boss::RespecRegistry.register(:necrozma_dawn_wings_respec, at_bars_remaining: 3,
                                                    nature: 17, # Quiet (Data/Studio/natures/quiet.json)
                                                    moves: %i[meteor_beam moongeist_beam earthquake photon_geyser])
    Battle::Effects::Boss::FormChangeRegistry.register(:necrozma_ultra_form, at_bars_remaining: 1, form: 30, ability: :neuroforce)
    Battle::Effects::Boss::RespecRegistry.register(:necrozma_ultra_respec, at_bars_remaining: 1,
                                                    nature: 11, # Hasty (Data/Studio/natures/hasty.json)
                                                    moves: %i[moongeist_beam sunsteel_strike photon_geyser dragon_pulse])

    pokemon = PFM::Pokemon.generate_from_hash(
      id: :necrozma, form: 1, level: level,
      ability: :prism_armor, item: :salac_berry,
      moves: %i[dragon_dance photon_geyser sunsteel_strike earthquake],
      stats: [31, 31, 31, 31, 31, 31], bonus: [252, 252, 252, 252, 252, 252], nature: :naive,
      boss: true, nb_bars_hp: 5, boss_aura: :psychic, boss_flare: true,
      boss_effects: %i[
        status_clear_boss
        stat_reset_boss
        last_stand_surge_boss
        necrozma_calls_clefairy
        necrozma_calls_pheromosa
        necrozma_calls_magearna
        necrozma_dawn_wings_form
        necrozma_dawn_wings_respec
        necrozma_dawn_wings_extras_boss
        necrozma_ultra_form
        necrozma_ultra_respec
        necrozma_ultra_extras_boss
      ]
    )

    call_battle_boss(pokemon)
  end

  # Forced SOS calls: 1st break (4 bars left) Clefairy, 2nd break (3 bars left, alongside the
  # Dawn-Wings awakening) Pheromosa, 3rd break (2 bars left) Magearna.
  # @note Class method so its blocks close over the class, not over a per-battle Interpreter instance
  #   that SOSBattles::BossCallRegistry would otherwise keep alive for the rest of the process.
  # @param level [Integer]
  def self.register_necrozma_reinforcements(level)
    SOSBattles::BossCallRegistry.register(:necrozma_calls_clefairy, at_bars_remaining: 4) do
      PFM::Pokemon.generate_from_hash(
        id: :clefairy, level: level,
        ability: :cute_charm, moves: %i[follow_me detect heal_pulse seismic_toss],
        stats: [31, 0, 31, 31, 31, 31], bonus: [248, 0, 8, 0, 0, 252], nature: :calm, item: :eviolite
      )
    end

    SOSBattles::BossCallRegistry.register(:necrozma_calls_pheromosa, at_bars_remaining: 3) do
      PFM::Pokemon.generate_from_hash(
        id: :pheromosa, level: level,
        ability: :beast_boost, moves: %i[close_combat lunge triple_axel coaching],
        stats: [31, 31, 31, 31, 31, 31], bonus: [4, 252, 0, 252, 0, 0], nature: :jolly, item: :focus_sash
      )
    end

    SOSBattles::BossCallRegistry.register(:necrozma_calls_magearna, at_bars_remaining: 2) do
      PFM::Pokemon.generate_from_hash(
        id: :magearna, level: level,
        ability: :soul_heart, moves: %i[shift_gear dazzling_gleam aura_sphere thunder_wave],
        stats: [31, 0, 31, 31, 31, 31], bonus: [252, 0, 0, 0, 252, 4], nature: :modest, item: :air_balloon
      )
    end
  end
end
