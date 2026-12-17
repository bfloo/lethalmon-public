class Game_Player
    STATE_APPEARANCE_SUFFIX[:underwater] = '_surf'
    STATE_MOVEMENT_INFO[:underwater] = [4, 4] # Same as surf
    def enter_in_underwater_state
      @state = :underwater
      update_move_parameter(:underwater)
      update_appearance(@pattern)
    end

      # Leave the surfing state
  def leave_underwater_state
    change_shadow_disabled_state(false)
    @underwater = false
    return_to_previous_state
  end
end