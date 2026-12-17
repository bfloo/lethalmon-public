class Interpreter
  # Combat contre Auguste, le Champion Feu
  def battle_auguste_feu
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 204 Battle! (Gym Leader Kanto)'
    bi.battle_id = 11

    trainer_id = case $game_variables[988]
    when 0
      115
    when 1
      116
    when 2
      267
    when 3
      582
    else
      758
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Adriane, la Championne Feu
  def battle_adriane_feu
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'ORAS 048 Battle! (Gym Leader)'
    bi.battle_id = 12

    trainer_id = case $game_variables[988]
    when 0
      117
    when 1
      118
    when 2
      268
    when 3
      587
    else
      763
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Armando, le Champion Feu
  def battle_armando_feu
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'Unova Gym Leader Battle Music'
    bi.battle_id = 13

    trainer_id = case $game_variables[988]
    when 0
      119
    when 1
      120
    when 2
      269
    when 3
      592
    else
      768
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Kabu
  def battle_kabu_feu
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'SwSh 060 Battle! (Gym Leader)'
    bi.battle_id = 25

    trainer_id = case $game_variables[988]
    when 0
      249
    when 1
      250
    when 2
      270
    when 3
      597
    else
      773
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

end
