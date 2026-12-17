module GamePlay
  class PlanetLog
    # Key-to-method mapping for automatic input update (button actions only)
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

    # Handle directional inputs: UP/DOWN navigate dungeon rows
    # @return [Boolean] false if input was consumed, true otherwise
    def update_navigation
      if Input.repeat?(:UP)
        play_cursor_se if @composition.move_up
        return false
      end

      if Input.repeat?(:DOWN)
        play_cursor_se if @composition.move_down
        return false
      end

      return true
    end

    # Confirm dungeon selection (A button)
    # Sets $game_switches[941] = true and $game_variables[999] = selected dungeon id
    def action_a
      return if @composition.empty?

      dungeon = @composition.selected_dungeon
      confirm_text = format(planet_log_text(3), Dungeon.display_name(@composition.selected_dungeon))
      choice = display_message_and_wait(confirm_text, 1, ext_text(311_110, 1), ext_text(311_110, 2))
      return unless choice == 0

      $bag.remove_item(:ticket_retour, 1) unless $game_switches[153] # Ticket Infini
      $game_variables[999] = dungeon[:id]
      $game_switches[941] = true
      Dungeon.increment_count
      play_decision_se
      @running = false
    end

    # Quit without selecting (B button)
    def action_b
      play_cancel_se
      @running = false
    end
  end
end
