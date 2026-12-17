class Interpreter
  # Combat contre Rachid, le Champion Plante
  def battle_rachid_plante
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'Unova Gym Leader Battle Music'
    bi.battle_id = 5

    trainer_id = case $game_variables[988]
    when 0
      43
    when 1
      60
    when 2
      224
    when 3 
      562
    else
      738
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end

  # Combat contre Erika, la Championne Plante
  def battle_erika_plante
    $game_temp.battle_can_lose = false
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'HGSS 204 Battle! (Gym Leader Kanto)'
    bi.battle_id = 6

    trainer_id = case $game_variables[988]
    when 0
      44
    when 1
      50
    when 2
      223
    when 3 
      552
    else
      728
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end


  # Combat contre Flo, la Championne Plante
  def battle_flo_plante
    $game_temp.battle_can_lose = false

    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = 'B2W2 210 Battle! (Gym Leader Sinnoh)'
    bi.battle_id = 7

    trainer_id = case $game_variables[988]
    when 0
      45
    when 1
      55
    when 2
      225
    when 3
      557
    else
      733
    end
    Battle::Logic::BattleInfo.add_trainer(bi, 1, trainer_id)
    $scene.setup_start_battle(Battle::Scene, bi)
    @wait_count = 2
  end
end
