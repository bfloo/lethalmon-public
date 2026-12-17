class Interpreter
  # Combat contre Ondine, la Championne Eau
  def battle_ondine_eau
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 204 Battle! (Gym Leader Kanto)'
    bi.battle_id = 8

    trainer_id = case $game_variables[988]
    when 0
      61
    when 1
      64
    when 2
      238
    when 3
      567
    else
      743
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Lovis, le Champion Eau
  def battle_lovis_eau
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'B2W2 210 Battle! (Gym Leader Sinnoh)'
    bi.battle_id = 9

    trainer_id = case $game_variables[988]
    when 0
      62
    when 1
      65
    when 2
      239
    when 3 
      572
    else
      748
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Amana, le Champion Eau
  def battle_amana_eau
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'Unova Gym Leader Battle Music'
    bi.battle_id = 10

    trainer_id = case $game_variables[988]
    when 0
      63
    when 1
      66
    when 2
      240
    when 3 
      577
    else 
      753
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
