module Battle
  module Effects
    class Boss
      # 2nd break (3 bars left): the item swap (White Herb -> Assault Vest) — the one thing
      # RespecRegistry (used for the nature/moveset half of this same build change, registered
      # alongside this symbol in boss_effects: below) has no slot for. Routed through the real
      # ItemChangeHandler (not a raw ivar write) so on_pre_item_change/on_post_item_change still
      # fire normally for whatever else is listening.
      class RayquazaSecondBuildItem < Boss
        def on_bar_break(handler, target, skill)
          return unless bar_threshold_crossed?(target, 3)

          mark_triggered!
          handler.logic.item_change_handler.change_item(:assault_vest, true, @target)
        end
      end

      register(:rayquaza_second_build_item_boss, RayquazaSecondBuildItem)
    end
  end
end

class Interpreter
  # Launches the Mega Rayquaza boss fight.
  #
  # Rayquaza enters in its base form and Mega Evolves before the first action choice (form 30,
  # Delta Stream) — see mega_on_entry_boss in 999 Misc Plugin Fixes/1 SOS Battle/050
  # BossMegaOnEntry.rb. Its base form's Air Lock never shows: the Mega Evolution lands before the
  # switch-in abilities trigger.
  #
  # On the 2nd break (3 bars left), its build changes: Naive, Draco Meteor replaces Earthquake
  # (RespecRegistry), White Herb swaps for Assault Vest (RayquazaSecondBuildItem above).
  # Like the other legendaries, everything is registered fresh on every launch since this script
  # (folder "7") loads before the registries it uses (folder "999").
  def start_rayquaza_fight
    level = highest_level

    Interpreter.register_rayquaza_reinforcements(level)
    Battle::Effects::Boss::RespecRegistry.register(:rayquaza_second_build, at_bars_remaining: 3,
                                                    nature: 14, # Naive (Data/Studio/natures/naive.json)
                                                    moves: %i[draco_meteor dragon_ascent v_create extreme_speed])

    pokemon = PFM::Pokemon.generate_from_hash(
      id: :rayquaza, level: level,
      item: :white_herb,
      moves: %i[dragon_ascent v_create earthquake extreme_speed],
      stats: [31, 31, 31, 31, 31, 31], bonus: [252, 252, 252, 252, 252, 252], nature: :jolly,
      boss: true, nb_bars_hp: 5, boss_aura: :dragon, boss_flare: true,
      boss_effects: %i[
        status_clear_boss
        stat_reset_boss
        last_stand_surge_boss
        mega_on_entry_boss
        rayquaza_second_build
        rayquaza_second_build_item_boss
        rayquaza_calls_arctozolt
        rayquaza_calls_malamar
        rayquaza_calls_genesect
      ]
    )

    call_battle_boss(pokemon)
  end

  # Forced SOS calls: 1st break (4 bars left) Arctozolt, 2nd break (3 bars left, alongside the build
  # change) Malamar, 3rd break (2 bars left) Genesect.
  # @note Class method so its blocks close over the class, not over a per-battle Interpreter instance
  #   that SOSBattles::BossCallRegistry would otherwise keep alive for the rest of the process.
  # @param level [Integer]
  def self.register_rayquaza_reinforcements(level)
    SOSBattles::BossCallRegistry.register(:rayquaza_calls_arctozolt, at_bars_remaining: 4) do
      PFM::Pokemon.generate_from_hash(
        id: :arctozolt, level: level,
        ability: :volt_absorb, moves: %i[icicle_spear bolt_beak stomping_tantrum rock_slide],
        stats: [31, 31, 31, 31, 31, 31], bonus: [0, 252, 0, 252, 0, 4], nature: :jolly, item: :assault_vest
      )
    end

    SOSBattles::BossCallRegistry.register(:rayquaza_calls_malamar, at_bars_remaining: 3) do
      PFM::Pokemon.generate_from_hash(
        id: :malamar, level: level,
        ability: :contrary, moves: %i[skill_swap topsy_turvy superpower foul_play],
        stats: [31, 31, 31, 31, 31, 31], bonus: [248, 8, 252, 0, 0, 0], nature: :impish, item: :focus_sash
      )
    end

    SOSBattles::BossCallRegistry.register(:rayquaza_calls_genesect, at_bars_remaining: 2) do
      PFM::Pokemon.generate_from_hash(
        id: :genesect, level: level,
        ability: :download, moves: %i[extreme_speed flamethrower bug_buzz flash_cannon],
        stats: [31, 31, 31, 31, 31, 31], bonus: [0, 4, 0, 252, 252, 0], nature: :hasty, item: :life_orb
      )
    end
  end
end
