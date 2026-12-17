class Interpreter
  # Lancement du combat contre l'infirmière
  def trainer_battle_infirmiere
    case $game_variables[988]
    when 0
      # 0 Badge
      start_trainer_battle(26, disable: 'C', enable: 'A')
    when 1
      # 1 Badge
      start_trainer_battle(29, disable: 'C', enable: 'A')
    when 2
      # 2 Badges
      start_trainer_battle(30, disable: 'C', enable: 'A')
    when 3
      # 3 Badges
      start_trainer_battle(712, disable: 'C', enable: 'A')
    when 4
      # 4 Badges
      start_trainer_battle(854, disable: 'C', enable: 'A')
    when 5
      # 5 Badges
      start_trainer_battle(855, disable: 'C', enable: 'A')
    when 6
      # 6 Badges
      # TODO
    when 7
      # 7 Badges
      # TODO
    else
      # 8 Badges
      # TODO
    end
  end

  def trainer_battle_red
    case $game_variables[988]
    when 0
      # 0 Badge
      start_trainer_battle(545)
    when 1
      # 1 Badge
      start_trainer_battle(546)
    when 2
      # 2 Badges
      start_trainer_battle(547)
    when 3
      # 3 Badges
      start_trainer_battle(723)
    when 4
      # 4 Badges
      start_trainer_battle(896)
    when 5
      # 5 Badges
      start_trainer_battle(897)
    when 6
      # 6 Badges
      # TODO
    when 7
      # 7 Badges
      # TODO
    else
      # 8 Badges
      # TODO
    end
  end

  def trainer_battle_buro
    case $game_variables[988]
    when 0
      # 0 Badge
      start_trainer_battle(658)
    when 1
      # 1 Badge
      start_trainer_battle(659)
    when 2
      # 2 Badges
      start_trainer_battle(660)
    when 3
      # 3 Badges
      start_trainer_battle(661)
    when 4
      # 4 Badges
      start_trainer_battle(898)
    when 5
      # 5 Badges
      start_trainer_battle(899)
    when 6
      # 6 Badges
      # TODO
    when 7
      # 7 Badges
      # TODO
    else
      # 8 Badges
      # TODO
    end
  end
end