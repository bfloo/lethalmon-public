class Game_Player
  # Check the common event call
  # @param new_x [Integer] the x position to check
  # @param new_y [Integer] the y position to check
  # @param z [Integer] the z of the event
  # @param d [Integer] the direction where to check
  def check_common_event_trigger_there(new_x, new_y, z, d)
    sys_tag = system_tag
    front_sys_tag = $game_map.system_tag(new_x, new_y)
    # Dive
    if terrain_tag == 6 && DIVE_TILE.include?(sys_tag)
      $game_temp.common_event_id = Game_CommonEvent::DIVE
    #Talus->
    elsif front_sys_tag == JumpR && $game_player.direction == 4 && $game_switches[Yuki::Sw::TalusJumper]
    $game_temp.common_event_id = Game_CommonEvent::TALUS
    #Talus<-
    elsif front_sys_tag == JumpL && $game_player.direction == 6 && $game_switches[Yuki::Sw::TalusJumper]
    $game_temp.common_event_id = Game_CommonEvent::TALUS
    #Talus\/
    elsif front_sys_tag == JumpD && $game_player.direction == 8 && $game_switches[Yuki::Sw::TalusJumper]
    $game_temp.common_event_id = Game_CommonEvent::TALUS
    #Talus/\
    elsif front_sys_tag == JumpU && $game_player.direction == 2 && $game_switches[Yuki::Sw::TalusJumper]
    $game_temp.common_event_id = Game_CommonEvent::TALUS
    # Headbutt
    elsif front_sys_tag == HeadButt
      $game_temp.common_event_id = Game_CommonEvent::HEADBUTT
    # Surf
    elsif !@surfing && SurfTag.include?(front_sys_tag) && z <= 1 && $game_map.passable?(x, y, d, nil)
      if $game_map.passable?(new_x, new_y, 10 - d, self) || Yuki::MapLinker.passable?(new_x, new_y, 10 - d, nil)
        $game_temp.common_event_id = Game_CommonEvent::SURF_ENTER
      end
    end
  end
end