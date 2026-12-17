class Interpreter
  # Combat contre Chuck, le Champion Combat
  def battle_chuck_combat
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 143 Battle! (Gym Leader Johto)'
    bi.battle_id = 17

    trainer_id = case $game_variables[988]
    when 0
      175
    when 1
      176
    when 2
      388
    when 3
      632
    else
      808
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end


  # Combat contre Bastien, le Champion Combat
  def battle_bastien_combat
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'ORAS 048 Battle! (Gym Leader)'
    bi.battle_id = 18

    trainer_id = case $game_variables[988]
    when 0
      177
    when 1
      178
    when 2
      389
    when 3
      637
    else
      813
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end


  # Combat contre Melina, la Championne Combat
  def battle_melina_combat
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'B2W2 210 Battle! (Gym Leader Sinnoh)'
    bi.battle_id = 19

    trainer_id = case $game_variables[988]
    when 0
      179
    when 1
      180
    when 2
      390
    when 3
      642
    else
      818
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end