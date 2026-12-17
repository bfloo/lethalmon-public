class Interpreter
  # Combat contre Voltere, Champion Electrik
  def battle_voltere_elec
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'ORAS 048 Battle! (Gym Leader)'
    bi.battle_id = 22

    trainer_id = case $game_variables[988]
    when 0
      205
    when 1
      206
    when 2
      373
    when 3
      681
    else
      853
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Tanguy, Champion Electrik
  def battle_tanguy_elec
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'B2W2 210 Battle! (Gym Leader Sinnoh)'
    bi.battle_id = 23

    trainer_id = case $game_variables[988]
    when 0
      207
    when 1
      208
    when 2
      374
    when 3
      686
    else
      860
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Lem, Champion Electrik
  def battle_lem_elec
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'XY 029 Battle! (Gym Leader)'
    bi.battle_id = 24

    trainer_id = case $game_variables[988]
    when 0
      209
    when 1
      210
    when 2
      375
    when 3
      691
    else
      865
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
