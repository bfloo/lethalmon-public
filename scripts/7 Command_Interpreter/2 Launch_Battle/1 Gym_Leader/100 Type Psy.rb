class Interpreter
  # Combat contre Morgane
  def battle_morgane_psy
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 204 Battle! (Gym Leader Kanto)'
    bi.battle_id = 35

    trainer_id = case $game_variables[988]
    when 0
      474
    when 1
      475
    when 2
      476
    when 3
      647
    else
      823
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Levy
  def battle_levy_psy
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'ORAS 048 Battle! (Gym Leader)'
    bi.battle_id = 36

    trainer_id = case $game_variables[988]
    when 0
      477
    when 1
      478
    when 2
      479
    when 3
      652
    else
      828 
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Tatia
  def battle_tatia_psy
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'ORAS 048 Battle! (Gym Leader)'
    bi.battle_id = 37

    trainer_id = case $game_variables[988]
    when 0
      480
    when 1
      481
    when 2
      482
    when 3
      657
    else
      833 
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
