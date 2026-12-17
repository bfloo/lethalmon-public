module GamePlay
  class ChooseStarter
    # Key-to-method mapping for automatic input update
    AIU_KEY2METHOD = {
      A: :action_a,
      B: :action_b
    }

    # Process all keyboard inputs for the scene
    # @return [Boolean] whether the next update step can proceed
    def update_inputs
      return false unless @composition.done?
      return false unless automatic_input_update(AIU_KEY2METHOD)

      return update_navigation
    end

    private

    # Handle directional navigation through the egg grid
    # @return [Boolean] false if navigation occurred, true otherwise
    def update_navigation
      if index_changed(:@col, :LEFT, :RIGHT, EGG_COLS - 1)
        play_cursor_se
        @composition.selected_index = grid_index
        return false
      end

      if index_changed(:@row, :UP, :DOWN, EGG_ROWS - 1)
        play_cursor_se
        @composition.selected_index = grid_index
        return false
      end

      return true
    end

    # Handle the A button press (confirm selection)
    # Plays buzzer if broken egg, otherwise prompts confirmation and sets game variable 120
    def action_a
      pokemon = @composition.selected_pokemon
      return play_buzzer_se if pokemon.nil?

      play_decision_se

      if pokemon.is_a?(PFM::Pokemon)
        warning_confirm_choose = display_message_and_wait(format(ext_text(1, 26), pokemon.name), 2, ext_text(311110, 1), ext_text(311110, 2))
        if warning_confirm_choose.zero?
          $game_variables[120] = get_original_index(pokemon)
          Audio.se_play('audio/se/SE_woosh_starter', 100, 100)
          display_message(format(ext_text(1, 27), pokemon.name))
          @running = false
        end
      end
    end

    # Handle the B button press (cancel selection)
    # Sets game variable 120 to 5000 to signal cancellation
    def action_b
      play_cancel_se
      $game_variables[120] = 5000
      @running = false
    end
  end
end
