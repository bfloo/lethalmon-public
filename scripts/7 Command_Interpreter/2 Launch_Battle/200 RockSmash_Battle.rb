class Interpreter
  def rocksmash_battle
    case $game_variables[988]
    when 0
      # 0 Badge
      $wild_battle.trigger_battle_by_group(data_group(271))
      launch_common_event(1)
    when 1
      # 1 Badge
      $wild_battle.trigger_battle_by_group(data_group(272))
      launch_common_event(1)
    when 2
      # 2 Badges
      $wild_battle.trigger_battle_by_group(data_group(273))
      launch_common_event(1)
    when 3
      # 3 Badges
      $wild_battle.trigger_battle_by_group(data_group(479))
      launch_common_event(1)
    when 4
      # 4 Badges
      $wild_battle.trigger_battle_by_group(data_group(703))
      launch_common_event(1)
    when 5
      # 5 Badges
      $wild_battle.trigger_battle_by_group(data_group(704))
      launch_common_event(1)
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