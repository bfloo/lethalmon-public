class Interpreter
  # Combat contre Valériane
  def battle_valeriane_fee
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'XY 029 Battle! (Gym Leader)'
    bi.battle_id = 29

    trainer_id = case $game_variables[988]
    when 0
      329
    when 1
      330
    when 2
      331
    when 3
      711
    else
      885 
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Oléa
  def battle_olea_fee
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'SM 150 Battle! (Elite Four)'
    bi.battle_id = 30

    trainer_id = case $game_variables[988]
    when 0
      343
    when 1
      344
    when 2
      345
    when 3
      717
    else
      890
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end


  # Combat contre Sally
  def battle_sally_fee
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'SwSh 060 Battle! (Gym Leader)'
    bi.battle_id = 31

    trainer_id = case $game_variables[988]
    when 0
      358
    when 1
      359
    when 2
      360
    when 3
      722
    else
      895
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
