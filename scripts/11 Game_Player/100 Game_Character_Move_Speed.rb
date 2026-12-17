# On enlève le -1 move_speed sur les escaliers
# On fait en sorte que le joueur soit toujours à vitesse 4 sur la Glace

class Game_Character
  def move_speed
    return (@in_swamp == 1 ? 2 : 1) if @in_swamp unless system_tag == DeepSand
    move_speed = original_move_speed
    sys_tag = system_tag
    if sys_tag == TIce
      move_speed = 4
    end
    return move_speed
  end
  
  # Detect if the event walks in a swamp or a deep swamp and change the Game_Character states.
  # @author Nuri Yuri
  def detect_swamp
    sys_tag = system_tag
    if sys_tag == SwampBorder
      change_shadow_disabled_state(true)
      @in_swamp = 1
    elsif sys_tag == DeepSwamp
      change_shadow_disabled_state(true)
      @in_swamp = 4 + (rand(2) == 0 ? 4 + rand(4) : 0)
    elsif sys_tag == DeepSand
      change_shadow_disabled_state(true)
      @in_swamp = 1
    else
      change_shadow_disabled_state(false)
      @in_swamp = false
    end
  end
end