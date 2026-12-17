class Interpreter
  # Combat contre Marion
  def battle_marion_tenebre
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 143 Battle! (Gym Leader Johto)'
    bi.battle_id = 65

    trainer_id = case $game_variables[988]
    when 0
      1356
    when 1
      1357
    when 2
      1358
    when 3
      1359
    else
      1360
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Danh
  def battle_danh_tenebre
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'SM 150 Battle! (Elite Four)'
    bi.battle_id = 66

    trainer_id = case $game_variables[988]
    when 0
      1361
    when 1
      1362
    when 2
      1363
    when 3
      1364
    else
      1365
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Peterson
  def battle_peterson_tenebre
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'SwSh 060 Battle! (Gym Leader)'
    bi.battle_id = 67

    trainer_id = case $game_variables[988]
    when 0
      1366
    when 1
      1367
    when 2
      1368
    when 3
      1369
    else
      1370
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
