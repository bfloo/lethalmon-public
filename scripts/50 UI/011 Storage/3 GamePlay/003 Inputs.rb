module GamePlay
  class PokemonStorage
    remove_const :SELECTION_MODE_ACTIONS
    # List of Action depending on the selection mode
    SELECTION_MODE_ACTIONS = {
      detailed: :action_a_detailed,
      fast: :action_a_fast,
      grouped: :action_a_grouped
    }
    remove_const :AIU_KEY2METHOD
    # List of method called by automatic_input_update when pressing on a key
    AIU_KEY2METHOD = {
      A: :action_a, B: :action_b, X: :action_x, Y: :action_y,
      L: :action_l2, R: :action_r2, L2: :action_l, R2: :action_r,
      LEFT: :action_left, RIGHT: :action_right, UP: :action_up, DOWN: :action_down
    }

    private


    # When player press L2 we update the battle_box index
    def action_l
      return play_buzzer_se if @mode_handler.mode != :battle

      play_cursor_se
      @storage.current_battle_box = (@storage.current_battle_box - 1) % @storage.battle_boxes.size
      refresh
    end

    # When player press R2 we update the battle_box index
    def action_r
      return play_buzzer_se if @mode_handler.mode != :battle

      play_cursor_se
      @storage.current_battle_box = (@storage.current_battle_box + 1) % @storage.battle_boxes.size
      refresh
    end

    # When player press R, the mode changes
    def action_r2
      play_cursor_se
      @mode_handler.swap_mode
      refresh
    end

    # When player press L, the selection mode changes
    def action_l2
      return play_buzzer_se if @moving_pokemon

      play_cursor_se
      @mode_handler.swap_selection_mode
      refresh
    end
  end
end
