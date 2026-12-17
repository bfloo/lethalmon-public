class Interpreter
  # Combat contre Pierre
  def battle_pierre_roche
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 204 Battle! (Gym Leader Kanto)'
    bi.battle_id = 26

    trainer_id = case $game_variables[988]
    when 0
      283
    when 1
      284
    when 2
      285
    when 3
      696
    else
      870
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Roxanne
  def battle_roxanne_roche
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'ORAS 048 Battle! (Gym Leader)'
    bi.battle_id = 27

    trainer_id = case $game_variables[988]
    when 0
      298
    when 1
      299
    when 2
      300
    when 3
      701
    else
      875
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end


  # Combat contre Pierrick
  def battle_pierrick_roche
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'B2W2 210 Battle! (Gym Leader Sinnoh)'
    bi.battle_id = 28

    trainer_id = case $game_variables[988]
    when 0
      313
    when 1
      314
    when 2
      315
    when 3
      706 
    else
      880
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
