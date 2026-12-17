class Interpreter
  # Launches the Giratina-Origin boss fight, in Inverse Battle (Yuki::Sw::BT_Inverse toggled on for
  # this fight only, off again once call_battle_boss returns — the intro message announcing it lives
  # in Data/Events/Battle/00500 Giratina.rb, this fight's own battle_id).
  #
  # Giratina enters already in Origin Forme (Levitate, no Griseous Orb needed) with its first build.
  # On the 2nd break (3 bars left) it fully respecs — nature, IVs, EVs and moveset all switch to its
  # second build, and its ability changes to Malédiction du Néant (see
  # 999 Misc Plugin Fixes/008 Malediction Du Neant.rb): every 2 turns from then on, a random primary
  # status strikes the opposing side. Like Kyogre/Zygarde, everything is registered fresh on every
  # launch since this script (folder "7") loads before the registries it uses (folder "999").
  def start_giratina_fight
    level = highest_level

    Interpreter.register_giratina_reinforcements(level)
    Battle::Effects::Boss::RespecRegistry.register(
      :giratina_second_build, at_bars_remaining: 3,
      nature: 10, stats: [31, 0, 31, 31, 31, 31], bonus: [252, 0, 252, 252, 252, 252],
      moves: %i[hex icy_wind psychic dragon_pulse], ability: :malediction_du_neant
    )

    $game_switches[Yuki::Sw::BT_Inverse] = true

    pokemon = PFM::Pokemon.generate_from_hash(
      id: :giratina, form: 1, level: level,
      ability: :levitate,
      moves: %i[ancient_power poltergeist dragon_pulse icy_wind],
      stats: [31, 31, 31, 31, 31, 31], bonus: [252, 252, 252, 252, 252, 252], nature: 2,
      boss: true, nb_bars_hp: 5, boss_aura: :ghost, boss_flare: true,
      boss_effects: %i[
        status_clear_boss
        stat_reset_boss
        last_stand_surge_boss
        giratina_calls_weavile
        giratina_second_build
        giratina_calls_meloetta
        giratina_calls_articuno
      ]
    )

    call_battle_boss(pokemon, battle_id: 500)
  end

  # Forced SOS calls: 1st break (4 bars left) Weavile, 2nd break (3 bars left, alongside the respec)
  # Meloetta-Pirouette, 3rd break (2 bars left) Articuno, which sets Hail the moment it lands.
  # @note Class method so its blocks close over the class, not over a per-battle Interpreter instance
  #   that SOSBattles::BossCallRegistry would otherwise keep alive for the rest of the process.
  # @param level [Integer]
  def self.register_giratina_reinforcements(level)
    SOSBattles::BossCallRegistry.register(:giratina_calls_weavile, at_bars_remaining: 4) do
      PFM::Pokemon.generate_from_hash(
        id: :weavile, level: level,
        ability: :pressure, moves: %i[power_up_punch poison_jab icicle_crash knock_off],
        stats: [31, 31, 31, 31, 31, 31], bonus: [4, 252, 0, 252, 0, 0], nature: 13, item: :focus_sash
      )
    end

    SOSBattles::BossCallRegistry.register(:giratina_calls_meloetta, at_bars_remaining: 3) do
      PFM::Pokemon.generate_from_hash(
        id: :meloetta, form: 1, level: level,
        ability: :serene_grace, moves: %i[return drain_punch thunder_punch triple_axel],
        stats: [31, 31, 31, 31, 31, 31], bonus: [0, 252, 0, 252, 0, 4], nature: 13, item: :assault_vest
      )
    end

    SOSBattles::BossCallRegistry.register(:giratina_calls_articuno, at_bars_remaining: 2, force_weather: :hail) do
      PFM::Pokemon.generate_from_hash(
        id: :articuno, level: level,
        ability: :pressure, moves: %i[blizzard aurora_veil hail air_slash],
        stats: [31, 0, 31, 31, 31, 31], bonus: [0, 0, 0, 252, 252, 4], nature: 10, item: :focus_sash
      )
    end
  end
end
