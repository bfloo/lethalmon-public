class Interpreter < Interpreter_RMXP
  def player_adjacent?
    return false if player_detection_disabled?

    event = $game_map.events[@event_id]
    player = $game_player

    # Check if the player is on an adjacent tile
    adjacent = [
      [event.x + 1, event.y],   # Right
      [event.x - 1, event.y],   # Left
      [event.x, event.y + 1],   # Down
      [event.x, event.y - 1]    # Up
    ]

    return adjacent.any? { |x, y| player.x == x && player.y == y }
  end
end