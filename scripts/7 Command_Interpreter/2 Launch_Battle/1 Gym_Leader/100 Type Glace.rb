class Interpreter
  # Combat contre Fredo
  def battle_fredo_glace
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 143 Battle! (Gym Leader Johto)'
    bi.battle_id = 68

    trainer_id = case $game_variables[988]
    when 0
      1431
    when 1
      1432
    when 2
      1433
    when 3
      1434
    else
      1435
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Gladys
  def battle_gladys_glace
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'B2W2 210 Battle! (Gym Leader Sinnoh)'
    bi.battle_id = 69

    trainer_id = case $game_variables[988]
    when 0
      1436
    when 1
      1437
    when 2
      1438
    when 3
      1439
    else
      1440
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Zhu
  def battle_zhu_glace
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'Unova Gym Leader Battle Music'
    bi.battle_id = 70

    trainer_id = case $game_variables[988]
    when 0
      1441
    when 1
      1442
    when 2
      1443
    when 3
      1444
    else
      1445
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
