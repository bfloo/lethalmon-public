class Interpreter


  def highest_level
    levels = (0..5)
      .map { |i| $actors[i] }
      .compact
      .map(&:level)

    return levels.max
  end

  def build_agent_party
    level = highest_level + 10

    agent_pokemon_pool.sample(3).map do |data|
      PFM::Pokemon.generate_from_hash(
        data.merge(level: level)
      )
    end
  end


  def start_agent_1_fight
    $game_temp.battle_can_lose = true
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    #bi.battle_bgm = 'Zame Battle Indigo League Prediction'
    #bi.defeat_bgm = 'BW 135 Victory!'

    party = build_agent_party

    bi.add_party(1, party, '???', text_get(29, 909), 'npc_agent01', nil, 120, 7, victory_text = text_get(47, 910), defeat_text = text_get(48, 910))
    $scene.call_scene(Battle::Scene, bi)
  end

  def start_agent_2_fight
    $game_temp.battle_can_lose = true
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    #bi.battle_bgm = 'Zame Battle Indigo League Prediction'
    #bi.defeat_bgm = 'BW 135 Victory!'

    party = build_agent_party

    bi.add_party(1, party, '???', text_get(29, 909), 'npc_agent02', nil, 120, 7, victory_text = text_get(47, 910), defeat_text = text_get(48, 910))
    $scene.call_scene(Battle::Scene, bi)
  end

  def agent_pokemon_pool
    [
      {
        id: :corviknight,
        ability: :pressure,
        moves: [:body_press, :brave_bird, :u_turn, :iron_head],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [252, 252, 0, 4, 0, 0],
        nature: 11,
        item: :rocky_helmet
      },
      {
        id: :hypno,
        ability: :insomnia,
        moves: [:psychic, :dazzling_gleam, :focus_blast, :shadow_ball],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [252, 0, 0, 4, 252, 0],
        nature: 15,
        item: :assault_vest
      },
      {
        id: :tentacruel,
        ability: :clear_body,
        moves: [:ice_beam, :giga_drain, :sludge_wave, :surf],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [0, 0, 0, 252, 252, 4],
        nature: 10,
        item: :black_sludge
      },
      {
        id: :gyarados,
        ability: :intimidate,
        moves: [:waterfall, :bounce, :crunch, :ice_fang],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [0, 252, 0, 252, 0, 4],
        nature: 13,
        item: :mystic_water
      },
      {
        id: :conkeldurr,
        ability: :guts,
        moves: [:close_combat, :drain_punch, :facade, :earthquake],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [252, 252, 0, 0, 0, 4],
        nature: 3,
        item: :flame_orb
      },
      {
        id: :archeops,
        moves: [:acrobatics, :dual_wingbeat, :rock_slide, :earthquake],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [0, 252, 0, 252, 0, 4],
        nature: 13,
        item: :sitrus_berry
      },
      {
        id: :electivire,
        ability: :motor_drive,
        moves: [:thunder_punch, :brick_break, :fire_punch, :ice_punch],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [0, 252, 0, 252, 0, 4],
        nature: 3,
        item: :shuca_berry
      },
      {
        id: :decidueye,
        moves: [:brave_bird, :leaf_blade, :spirit_shackle, :shadow_sneak],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [0, 252, 0, 252, 0, 4],
        nature: 13,
        item: :choice_band
      },
      {
        id: :slowking,
        form: 1,
        ability: :own_tempo,
        moves: [:flamethrower, :psychic, :sludge_bomb, :earthquake],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [252, 4, 0, 0, 252, 0],
        nature: 17,
        item: :black_sludge
      },
      {
        id: :incineroar,
        ability: :intimidate,
        moves: [:darkest_lariat, :flare_blitz, :fake_out, :brick_break],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [252, 252, 0, 0, 0, 4],
        nature: 3,
        item: :sitrus_berry
      },
      {
        id: :manectric,
        ability: :lighting_rod,
        moves: [:thunderbolt, :hyper_voice, :flamethrower, :signal_beam],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [4, 0, 0, 252, 252, 0],
        nature: 10,
        item: :choice_specs
      },
      {
        id: :noivern,
        ability: :infiltrator,
        moves: [:dragon_pulse, :boomburst, :flamethrower, :air_slash],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [4, 0, 0, 252, 252, 0],
        nature: 10,
        item: :life_orb
      },
      {
        id: :garchomp,
        ability: :sand_veil,
        moves: [:dragon_claw, :earthquake, :iron_head, :rock_slide],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [4, 252, 0, 252, 0, 0],
        nature: 13,
        item: :yache_berry
      },
      {
        id: :staraptor,
        ability: :intimidate,
        moves: [:close_combat, :brave_bird, :double_edge, :quick_attack],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [4, 252, 0, 252, 0, 0],
        nature: 13,
        item: :assault_vest
      },
      {
        id: :crawdaunt,
        ability: :adaptability,
        moves: [:aqua_jet, :knock_off, :crabhammer, :close_combat],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [252, 252, 0, 0, 0, 4],
        nature: 3,
        item: :life_orb
      },
      {
        id: :beheeyem,
        ability: :analytic,
        moves: [:psychic, :dark_pulse, :meteor_beam, :flash_cannon],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [252, 0, 4, 0, 252, 0],
        nature: 15,
        item: :power_herb
      },
      {
        id: :machamp,
        ability: :no_guard,
        moves: [:dynamic_punch, :bullet_punch, :rock_slide, :ice_punch],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [252, 252, 0, 0, 0, 4],
        nature: 3,
        item: :assault_vest
      },
      {
        id: :delphox,
        ability: :blaze,
        moves: [:flamethrower, :psyshock, :dazzling_gleam, :signal_beam],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [4, 0, 0, 252, 252, 0],
        nature: 10,
        item: :life_orb
      },
      {
        id: :crobat,
        ability: :infiltrator,
        moves: [:acrobatics, :leech_life, :facade, :cross_poison],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [4, 252, 0, 252, 0, 0],
        nature: 3,
        item: :flying_gem
      },
      {
        id: :weavile,
        ability: :pressure,
        moves: [:brick_break, :icicle_crash, :ice_shard, :knock_off],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [4, 252, 0, 252, 0, 0],
        nature: 3,
        item: :focus_sash
      },
      {
        id: :magnezone,
        ability: :magnet_pull,
        moves: [:discharge, :flash_cannon, :signal_beam, :volt_switch],
        stats: [31, 31, 31, 31, 31, 31],
        bonus: [4, 0, 0, 252, 252, 0],
        nature: 10,
        item: :focus_band
      }
    ]
  end
# bonus EV array : ([hp, atk, dfe, speed, ats, dfs])
end
