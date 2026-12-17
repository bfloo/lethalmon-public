module GamePlay
  class PlanetTicket
    # Actions mapped to ctrl buttons (A=Confirm, X=nil, Y=nil, B=Quit)
    MOUSE_BUTTON_ACTIONS = [:action_a, nil, nil, :action_b]

    # Update mouse interactions
    # @param moved [Boolean] if the mouse moved during the frame
    # @return [Boolean] if the thing after can update
    def update_mouse(moved)
      return false unless @composition.done?
      return false if update_mouse_wheel
      return false if update_mouse_click

      return update_ctrl_button_mouse
    end

    private

    # Handle ctrl button clicks (Confirm, Quit)
    # @return [false]
    def update_ctrl_button_mouse
      update_mouse_ctrl_buttons(@base_ui.ctrl, MOUSE_BUTTON_ACTIONS)
      return false
    end

    # Detect mouse click: confirm if on selection, move toward clicked slot otherwise
    # @return [Boolean] true if a click was handled
    def update_mouse_click
      return false unless Mouse.trigger?(:LEFT)

      delta = @composition.mouse_delta_index
      return false if delta.nil?

      if delta == 0
        action_a
      else
        move_toward_delta(delta)
      end

      return true
    end

    # Handle mouse wheel to scroll the biome list
    # @return [Boolean] true if wheel was used
    def update_mouse_wheel
      return false if Mouse.wheel == 0

      delta = -Mouse.wheel
      Mouse.wheel = 0
      move_toward_delta(delta)

      return true
    end

    # Move selection one step toward the given delta direction
    # @param delta [Integer] negative = move up, positive = move down
    def move_toward_delta(delta)
      if delta < 0
        play_cursor_se if @composition.move_up
      else
        play_cursor_se if @composition.move_down
      end
    end
  end
end
