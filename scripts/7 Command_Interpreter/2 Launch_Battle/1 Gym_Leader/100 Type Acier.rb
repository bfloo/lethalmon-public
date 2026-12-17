class Interpreter
  # Combat contre Jasmine, la Championne Acier
  def battle_jasmine_acier
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 143 Battle! (Gym Leader Johto)'
    bi.battle_id = 52

    trainer_id = case $game_variables[988]
    when 0
      991
    when 1
      1006
    when 2
      1021
    when 3
      1036
    else
      1051
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end


  # Combat contre Charles, le Champion Acier
  def battle_charles_acier
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'B2W2 210 Battle! (Gym Leader Sinnoh)'
    bi.battle_id = 53

    trainer_id = case $game_variables[988]
    when 0
      996
    when 1
      1011
    when 2
      1026
    when 3
      1041
    else
      1056
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end


  # Combat contre Dhilan, le Champion Acier
  def battle_dhilan_acier
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'SwSh 140 Battle! (Peony)'
    bi.battle_id = 53

    trainer_id = case $game_variables[988]
    when 0
      1001
    when 1
      1016
    when 2
      1031
    when 3
      1046
    else
      1061
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end