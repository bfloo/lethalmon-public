class Game_Player
    # @return [Hash{map_id=>Array<map_id, offset_x, offset_y>}] list of falling hole info
    remove_const :FALLING_HOLES
    FALLING_HOLES = {
      7 => [7, 0, 35],
      26 => [26, 0, -17]
    }

    FALLING_NEW_HOLES = {
      26 => [26, 26, 98],
      64 => [87, 15, 45]
    }

    # Pour pouvoir tomber sur des coordonnées précises au lieu d'un déplacement
    def falling_new_hole_cave
      return unless (hole_data = FALLING_NEW_HOLES[$game_map.map_id])
      $game_temp.player_transferring = true
      $game_temp.player_new_map_id = hole_data[0]
      $game_temp.player_new_x = hole_data[1]
      $game_temp.player_new_y = hole_data[2]
      $game_temp.player_new_direction = @direction
    end

    def falling_from_hole(map, x, y)
      $game_temp.player_transferring = true
      $game_temp.player_new_map_id = map
      $game_temp.player_new_x = x
      $game_temp.player_new_y = y
      $game_temp.player_new_direction = @direction
    end
end