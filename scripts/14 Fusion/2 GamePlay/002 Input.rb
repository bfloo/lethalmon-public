module GamePlay
  class Fusion
    # Key-to-method mapping for automatic input update (button actions only)
    AIU_KEY2METHOD = {
      A: :activate_current_focus,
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

    # Move the navigation cursor with the directional keys
    # @return [Boolean]
    def update_navigation
      %i[UP DOWN LEFT RIGHT].each do |key|
        next unless Input.repeat?(key)

        play_cursor_se
        @composition.move_cursor(key.downcase)
        return false
      end

      return true
    end

    # Activate whatever the cursor currently focuses — A button (keyboard, gamepad or mouse click)
    def activate_current_focus
      case @composition.focus_kind
      when :select then perform_select
      when :remove then play_cursor_se if @composition.remove_last!
      when :fuse then perform_fusion
      when :toggle
        @composition.toggle_stat_mode!
        play_cursor_se
      when :move
        play_cursor_se if @composition.toggle_focused_move
      end
    end

    # Open the party menu to fill the next empty slot
    def perform_select
      unless @composition.next_empty_slot
        display_message_and_wait(ext_text(TEXT_FILE_ID, 18))
        return
      end

      chosen_index = nil
      GamePlay.open_party_menu_to_select_pokemon($actors) do |scene|
        index = scene.return_data
        chosen_index = index if index.is_a?(Integer) && index >= 0
      end
      return unless chosen_index

      # The party menu scene has fully returned control at this point: only now is it
      # safe to open another blocking window (message box) without freezing the game.
      if @composition.assign_next(chosen_index)
        play_cursor_se
      else
        display_message_and_wait(ext_text(TEXT_FILE_ID, 19))
      end
    end

    # Create the fused Pokemon and close the scene
    def perform_fusion
      unless @composition.fusion_ready?
        display_message_and_wait(@composition.fusion_blocker_message)
        return
      end

      fused = @composition.perform_fusion!
      return unless fused

      display_message_and_wait(format(ext_text(TEXT_FILE_ID, 20), name: fused.given_name))
      @running = false
    end

    # Quit the scene — B button
    def action_b
      play_cancel_se
      @running = false
    end
  end
end
