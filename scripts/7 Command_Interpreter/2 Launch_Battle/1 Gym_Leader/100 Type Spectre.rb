class Interpreter
  # Combat contre Mortimer
  def battle_mortimer_spectre
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 143 Battle! (Gym Leader Johto)'
    bi.battle_id = 55

    trainer_id = case $game_variables[988]
    when 0
      1086
    when 1
      1087
    when 2
      1096
    when 3
      1111
    else
      1126
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Kimera
  def battle_kimera_spectre
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'B2W2 210 Battle! (Gym Leader Sinnoh)'
    bi.battle_id = 56

    trainer_id = case $game_variables[988]
    when 0
      1088
    when 1
      1089
    when 2
      1101
    when 3
      1116
    else
      1131
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Alistair
  def battle_alistair_spectre
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'SwSh 060 Battle! (Gym Leader)'
    bi.battle_id = 57

    trainer_id = case $game_variables[988]
    when 0
      1090
    when 1
      1091
    when 2
      1106
    when 3
      1121
    else
      1136
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
