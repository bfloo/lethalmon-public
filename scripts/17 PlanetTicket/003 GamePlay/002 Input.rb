module GamePlay
  class PlanetTicket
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

    # Handle directional inputs: UP/DOWN navigate biome rows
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

    # Confirm biome selection (A button)
    def action_a
      biome = @composition.selected_biome
      confirm_text = format(planet_text(3), biome: @composition.selected_biome_name)
      choice = display_message_and_wait(confirm_text, 1, ext_text(311_110, 1), ext_text(311_110, 2))
      return unless choice == 0

      dungeon = Dungeon.get_random(biome, choose: true)
      unless dungeon
        display_message_and_wait(planet_text(4))
        return
      end

      $bag.remove_item(:ticket_planete, 1) unless $game_switches[152] # Ticket Infini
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
