class Interpreter
  # Combat contre Hector
  def battle_hector_insecte
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 143 Battle! (Gym Leader Johto)'
    bi.battle_id = 32

    trainer_id = case $game_variables[988]
    when 0
      427
    when 1
      428
    when 2
      429
    when 3
      617
    else
      793
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end


  # Combat contre Artie
  def battle_artie_insecte
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'Unova Gym Leader Battle Music'
    bi.battle_id = 33

    trainer_id = case $game_variables[988]
    when 0
      430
    when 1
      431
    when 2
      432
    when 3
      622
    else
      798
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end


  # Combat contre Violette
  def battle_violette_insecte
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'XY 029 Battle! (Gym Leader)'
    bi.battle_id = 34

    trainer_id = case $game_variables[988]
    when 0
      433
    when 1
      434
    when 2
      435
    when 3
      627
    else
      803
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
