class Interpreter
  # Combat contre Albert
  def battle_albert_vol
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 143 Battle! (Gym Leader Johto)'
    bi.battle_id = 48

    trainer_id = case $game_variables[988]
    when 0
      914
    when 1
      931
    when 2
      946
    when 3
      961
    else
      976
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Alizée
  def battle_alizee_vol
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'ORAS 048 Battle! (Gym Leader)'
    bi.battle_id = 49

    trainer_id = case $game_variables[988]
    when 0
      921
    when 1
      936
    when 2
      951
    when 3
      966
    else
      981
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Carolina
  def battle_carolina_vol
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'Unova Gym Leader Battle Music'
    bi.battle_id = 50

    trainer_id = case $game_variables[988]
    when 0
      926
    when 1
      941
    when 2
      956
    when 3
      971
    else
      986
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
