class Interpreter
  # Combat contre Sandra, la Championne Dragon
  def battle_sandra_dragon
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 143 Battle! (Gym Leader Johto)'
    bi.battle_id = 61

    trainer_id = case $game_variables[988]
    when 0
      1216
    when 1
      1231
    when 2
      1246
    when 3
      1261
    else
      1276
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end


  # Combat contre Watson, le Champion Dragon
  def battle_watson_dragon
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'Unova Gym Leader Battle Music'
    bi.battle_id = 62

    trainer_id = case $game_variables[988]
    when 0
      1221
    when 1
      1236
    when 2
      1251
    when 3
      1266
    else
      1281
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end


  # Combat contre Roy, le Champion Dragon
  def battle_roy_dragon
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'SwSh 060 Battle! (Gym Leader)'
    bi.battle_id = 63

    trainer_id = case $game_variables[988]
    when 0
      1226
    when 1
      1241
    when 2
      1256
    when 3
      1271
    else
      1286
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end