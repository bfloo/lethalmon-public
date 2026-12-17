class Interpreter
  # Launches the Vaelis rematch boss fight.
  def start_vaelis_rematch_fight
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'Elite Overdrive - 0xStou - from 0xStou'
    bi.defeat_bgm = 'BW 413 Victory! (Champion)'
    party = []
    # Pheromosa
    party << PFM::Pokemon.generate_from_hash(id: :pheromosa, level: 100, ability: :beast_boost, moves: [:triple_axel, :close_combat, :lunge, :poison_jab],
      stats: [31, 31, 31, 31, 31, 31], bonus: [4, 252, 0, 252, 0, 0], nature: :jolly, item: :expert_belt, boss: true, nb_bars_hp: 2,
      boss_effects: [:beast_web_boss], boss_aura: :bug)
    # Latios
    party << PFM::Pokemon.generate_from_hash(id: :latios, level: 100, gender: 1, ability: :levitate, moves: [:calm_mind, :psychic, :mystical_fire, :draco_meteor],
      stats: [31, 0, 31, 31, 31, 31], bonus: [4, 0, 0, 252, 252, 0], nature: :timid, item: :latiosite, boss: true, nb_bars_hp: 2,
      boss_effects: [:psychic_field_boss, :gravity_surge_boss], boss_aura: :dragon)
    # Excadrill
    party << PFM::Pokemon.generate_from_hash(id: :excadrill, level: 100, ability: :sand_rush, moves: [:swords_dance, :earthquake, :rock_slide, :iron_head],
      stats: [31, 31, 31, 31, 31, 31], bonus: [4, 252, 0, 252, 0, 0], nature: :adamant, item: :weakness_policy, boss: true, nb_bars_hp: 2,
      boss_effects: [:sand_field_boss], boss_aura: :ground)
    # Zapdos-Galar
    party << PFM::Pokemon.generate_from_hash(id: :zapdos, form: 1, level: 100, ability: :defiant, moves: [:thunderous_kick, :blaze_kick, :acrobatics, :throat_chop],
      stats: [31, 31, 31, 31, 31, 31], bonus: [4, 252, 0, 252, 0, 0], nature: :jolly, item: :liechi_berry, boss: true, nb_bars_hp: 2,
      boss_effects: [:cyclone_switch_boss], boss_aura: :fighting)
    # Primarina
    party << PFM::Pokemon.generate_from_hash(id: :primarina, level: 100, ability: :liquid_voice, moves: [:calm_mind, :hyper_voice, :moonblast, :ice_beam],
      stats: [31, 0, 31, 31, 31, 31], bonus: [252, 0, 0, 0, 252, 4], nature: :modest, item: :throat_spray, boss: true, nb_bars_hp: 2,
      boss_effects: [:rain_field_boss], boss_aura: :water)
    # Blacephalon
    party << PFM::Pokemon.generate_from_hash(id: :blacephalon, level: 100, ability: :beast_boost, moves: [:mind_blown, :shadow_ball, :psyshock, :dark_pulse],
      stats: [31, 0, 31, 31, 31, 31], bonus: [0, 0, 0, 252, 252, 4], nature: :timid, item: :choice_specs, boss: true, nb_bars_hp: 2,
      boss_effects: [:blacephalon_sheer_force_boss], boss_aura: :fire)
    bag = PFM::Bag.new
    bag.add_item(:full_restore, 4)
    bag.add_item(:mega_bracelet, 1)
    bi.add_party(1, party, 'Vaelis', text_get(29, 908), 'Maitre_Vaelis', bag, 650, ai_level = 7, victory_text = text_get(47, 908), defeat_text = text_get(48, 908))
    run_and_bun_ai(bi)
    #bi.battle_id =
    $scene.call_scene(Battle::Scene, bi)
  end
end
