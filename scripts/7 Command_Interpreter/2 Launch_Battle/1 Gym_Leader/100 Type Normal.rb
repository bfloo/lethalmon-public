class Interpreter
  # Combat contre Blanche, la Championne Normal
  def battle_blanche_normal
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 143 Battle! (Gym Leader Johto)'
    bi.battle_id = 14

    trainer_id = case $game_variables[988]
    when 0
      129
    when 1
      130
    when 2
      542
    when 3
      602
    else
      778
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Norman, le Champion Normal
  def battle_norman_normal
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'ORAS 048 Battle! (Gym Leader)'
    bi.battle_id = 15

    trainer_id = case $game_variables[988]
    when 0
      139
    when 1
      140
    when 2
      543
    when 3 
      607
    else
      783 
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Aloe, la Championne Normal
  def battle_aloe_normal
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'Unova Gym Leader Battle Music'
    bi.battle_id = 16

    trainer_id = case $game_variables[988]
    when 0
      149
    when 1
      150
    when 2
      544
    when 3 
      612
    else
      788
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
