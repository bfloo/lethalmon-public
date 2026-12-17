def hall_of_fame_last(filename_bgm = 'audio/bgm/Hall-of-Fame')
  victory = GamePlay::HallOfFameHistory.latest_victory
  return false unless victory

  GamePlay::HallOfFameHistory.prepare_open(:last, selected_victory: victory)
  GamePlay.open_hall_of_fame(filename_bgm, GamePlay::HallOfFameHistory.entry_value(victory, :mode) || :league)
  return true
end

def hall_of_fame_history(filename_bgm = 'audio/bgm/Hall-of-Fame')
  victories = GamePlay::HallOfFameHistory.sorted_history
  return false if victories.empty?

  GamePlay::HallOfFameHistory.prepare_open(:history, victories: victories, selected_victory: victories.first)
  GamePlay.open_hall_of_fame(filename_bgm, GamePlay::HallOfFameHistory.entry_value(victories.first, :mode) || :league)
  return true
end
