class Interpreter

  def start_vaelis_fight
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'Elite Overdrive - 0xStou - from 0xStou'
    bi.defeat_bgm = 'BW 413 Victory! (Champion)'
    party = []
    # Greninja
    party << PFM::Pokemon.generate_from_hash(id: :greninja, level: 70, ability: :protean, moves:[:spikes, :scald, :u_turn, :dark_pulse],
      stats: [31, 31, 31, 31, 31, 31], bonus:[0, 0, 0, 252, 252, 4], nature: 11, item: :life_orb, boss: true, nb_bars_hp: 2,
      boss_effects: [:spike_field_boss], boss_aura: :water)
    # Latios
    party << PFM::Pokemon.generate_from_hash(id: :latios, level: 72, moves:[:earthquake, :draco_meteor, :psychic, :ice_beam],
      stats: [31, 31, 31, 31, 31, 31], bonus:[0, 4, 0, 252, 252, 0], nature: 14, item: :latiosite, boss: true, nb_bars_hp: 2,
      boss_effects: [:psychic_field_boss, :gravity_surge_boss], boss_aura: :dragon)
    # Kartana
    party << PFM::Pokemon.generate_from_hash(id: :kartana, level: 70, moves:[:swords_dance, :leaf_blade, :smart_strike, :knock_off],
      stats: [31, 31, 31, 31, 31, 31], bonus:[0, 252, 0, 252, 0, 4], nature: 13, item: :expert_belt, boss: true, nb_bars_hp: 2,
      boss_effects: [:grassy_field_boss], boss_aura: :grass)
    # Mismagius
    party << PFM::Pokemon.generate_from_hash(id: :mismagius, level: 70, moves:[:nasty_plot, :mystical_fire, :shadow_ball, :dazzling_gleam],
      stats: [31, 31, 31, 31, 31, 31], bonus:[0, 0, 0, 252, 252, 4], nature: 10, item: :expert_belt, boss: true, nb_bars_hp: 2,
      boss_effects: [:iron_focus_boss], boss_aura: :ghost)
    # Minior
    party << PFM::Pokemon.generate_from_hash(id: :minior, level: 70, moves:[:shell_smash, :earthquake, :rock_slide, :acrobatics],
      stats: [31, 31, 31, 31, 31, 31], bonus:[0, 252, 0, 252, 0, 4], nature: 3, item: :white_herb, boss: true, nb_bars_hp: 2,
      boss_effects: [:shell_burst_boss], boss_aura: :rock)
    # Mienshao
    party << PFM::Pokemon.generate_from_hash(id: :mienshao, level: 70, moves:[:u_turn, :brick_break, :poison_jab, :acrobatics],
      stats: [31, 31, 31, 31, 31, 31], bonus:[0, 252, 0, 252, 0, 4], nature: 13, item: :fighting_gem, boss: true, nb_bars_hp: 2,
      boss_effects: [:power_surge_boss], boss_aura: :fighting)
    bag = PFM::Bag.new
    bag.add_item(:full_restore, 4)
    bag.add_item(:mega_bracelet, 1)
    bi.add_party(1, party, 'Vaelis', text_get(29, 908), 'Maitre_Vaelis', bag, 120, ai_level = 7, victory_text = text_get(47, 908), defeat_text = text_get(48, 908))
    run_and_bun_ai(bi)
    #bi.battle_id =
    $scene.call_scene(Battle::Scene, bi)
  end
end
