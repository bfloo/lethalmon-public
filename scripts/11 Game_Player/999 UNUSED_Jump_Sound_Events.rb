# Visiblement les events refont du bruit quand ils jump donc plus besoin de ça
=begin
class Game_Character
    # Update of the jump animation
    JUMP_SE = 'audio/se/jump'
  def update_jump
    Audio.se_play(JUMP_SE) if @jump_count == @jump_peak * 2
    @jump_count -= 1
    @real_x = ((@real_x * @jump_count + @x * 128) / (@jump_count + 1))
    @real_y = ((@real_y * @jump_count + @y * 128) / (@jump_count + 1))
    return if @jump_count > 0
    # Fix pattern and push dust particle
    @pattern = 0
    Scheduler::EventTasks.trigger(:end_jump, self)
  end
end
=end