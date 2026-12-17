class Interpreter
  # Combat contre Terry
  def battle_terry_sol
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'DPPT 118 Battle! (Elite Four)'
    bi.battle_id = 58

    trainer_id = case $game_variables[988]
    when 0
      1141
    when 1
      1156
    when 2
      1171
    when 3
      1186
    else
      1201
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Bardane
  def battle_bardane_sol
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'Unova Gym Leader Battle Music'
    bi.battle_id = 59

    trainer_id = case $game_variables[988]
    when 0
      1146
    when 1
      1161
    when 2
      1176
    when 3
      1191
    else
      1206
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Paulie
  def battle_paulie_sol
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'SM 150 Battle! (Elite Four)'
    bi.battle_id = 60

    trainer_id = case $game_variables[988]
    when 0
      1151
    when 1
      1166
    when 2
      1181
    when 3
      1196
    else
      1211
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
