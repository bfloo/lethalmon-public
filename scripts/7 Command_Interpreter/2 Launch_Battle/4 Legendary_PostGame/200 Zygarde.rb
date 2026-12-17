class Interpreter
  # Launches the Zygarde boss fight.
  #
  # Zygarde enters in its 50% Forme and, on the 2nd break (3 bars left), reveals its Complete Forme
  # (official stats, kept on Aura Break rather than Power Construct — that ability's whole job is
  # auto-triggering this exact transition, which serves no purpose once already in Complete Forme)
  # with the same clean mosaic transition Mimikyu/Castform/Power Construct use — see FormChangeRegistry in
  # 999 Misc Plugin Fixes/1 SOS Battle/030 BossFormChangeEffect.rb — at the same break its moveset
  # swaps to match. Every forced SOS call Mega Evolves the moment it lands, with its animation,
  # without holding the Mega Stone — see PFM::Pokemon#force_mega_evolve! in
  # 999 Misc Plugin Fixes/006 Forced Transformations.rb. Like Kyogre, everything is registered fresh
  # on every launch since this script (folder "7") loads before the registries it uses (folder "999").
  def start_zygarde_fight
    level = highest_level

    Interpreter.register_zygarde_reinforcements(level)
    Battle::Effects::Boss::MovesetSwapRegistry.register(:zygarde_phase2_moveset, at_bars_remaining: 3,
                                                          moves: %i[thousand_arrows extreme_speed coil core_enforcer])
    Battle::Effects::Boss::FormChangeRegistry.register(:zygarde_100_form, at_bars_remaining: 3, form: 3, ability: :aura_break)

    pokemon = PFM::Pokemon.generate_from_hash(
      id: :zygarde, form: 1, level: level,
      ability: :aura_break,
      moves: %i[core_enforcer dragon_dance extreme_speed thousand_arrows],
      stats: [31, 31, 31, 31, 31, 31], bonus: [252, 252, 252, 252, 252, 252], nature: 14,
      boss: true, nb_bars_hp: 5, boss_aura: :dragon, boss_flare: true,
      boss_effects: %i[
        status_clear_boss
        stat_reset_boss
        last_stand_surge_boss
        sand_trap_boss
        zygarde_calls_tyranitar
        zygarde_calls_altaria
        zygarde_100_form
        zygarde_phase2_moveset
        zygarde_calls_gallade
      ]
    )

    call_battle_boss(pokemon)
  end

  # Forced SOS calls, each Mega Evolving the instant it lands: 1st break (4 bars left) Tyranitar,
  # 2nd break (3 bars left) Altaria, 3rd break (2 bars left) Gallade. Built as their base species —
  # force_mega_evolve! reads their own Mega Evolution data, no Mega Stone or item needed.
  # @note Class method so its blocks close over the class, not over a per-battle Interpreter instance
  #   that SOSBattles::BossCallRegistry would otherwise keep alive for the rest of the process.
  # @param level [Integer]
  def self.register_zygarde_reinforcements(level)
    SOSBattles::BossCallRegistry.register(:zygarde_calls_tyranitar, at_bars_remaining: 4, force_mega_evolve: true) do
      PFM::Pokemon.generate_from_hash(
        id: :tyranitar, level: level,
        ability: :sand_stream, moves: %i[rock_slide body_press stomping_tantrum lash_out], item: :smooth_rock,
        stats: [15, 15, 15, 15, 15, 15], bonus: [252, 252, 0, 0, 0, 4], nature: 3
      )
    end

    SOSBattles::BossCallRegistry.register(:zygarde_calls_altaria, at_bars_remaining: 3, force_mega_evolve: true) do
      PFM::Pokemon.generate_from_hash(
        id: :altaria, level: level,
        ability: :natural_cure, moves: %i[captivate hyper_voice dragon_pulse heat_wave], item: :throat_spray,
        stats: [15, 15, 15, 15, 15, 15], bonus: [4, 252, 0, 252, 0, 0], nature: 10
      )
    end

    SOSBattles::BossCallRegistry.register(:zygarde_calls_gallade, at_bars_remaining: 2, force_mega_evolve: true) do
      PFM::Pokemon.generate_from_hash(
        id: :gallade, level: level,
        ability: :steadfast, moves: %i[swords_dance sacred_sword leaf_blade zen_headbutt], item: :salac_berry,
        stats: [15, 15, 15, 15, 15, 15], bonus: [4, 252, 0, 252, 0, 0], nature: 3
      )
    end
  end
end
