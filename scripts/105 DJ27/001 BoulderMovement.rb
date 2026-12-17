class Interpreter

  # Move the current event (boulder) in the direction the player is currently facing
  # @param other_event_id [Integer, nil] id of another event to move alongside the current one
  def move_boulder(other_event_id = nil)
    main_boulder = get_character(0)
    return unless main_boulder

    direction = $game_player.direction
    # Protection against softlock: the main boulder never moves if its own path is blocked
    return unless main_boulder.passable?(main_boulder.x, main_boulder.y, direction)

    secondary_boulder = other_event_id ? get_character(other_event_id) : nil
    # The secondary boulder only follows if its own path is free ; otherwise it simply stays behind
    secondary_boulder = nil if secondary_boulder && !secondary_boulder.passable?(secondary_boulder.x, secondary_boulder.y, direction)

    Audio.se_play("Audio/SE/HM_Strength", 80, 100)
    [main_boulder, secondary_boulder].compact.each do |boulder|
      case direction
      when 2
        boulder.move_down(false)
      when 4
        boulder.move_left(false)
      when 6
        boulder.move_right(false)
      when 8
        boulder.move_up(false)
      end
    end
  end

  def is_boulder_here?(id_event, x, y)
    boulder = get_character(id_event)
    return true if boulder && boulder.x == x && boulder.y == y
    return false
  end
end