module GamePlay
  class Fusion
    # Actions mapped to the bottom ctrl buttons (A activates the current focus, B quits)
    MOUSE_BUTTON_ACTIONS = [:activate_current_focus, nil, nil, :action_b]

    # Update mouse interactions
    # @param moved [Boolean] if the mouse moved during the frame
    # @return [Boolean] if the thing after can update
    def update_mouse(moved)
      return false if moved && @composition.sync_focus_to_mouse
      return false if update_mouse_click

      return update_ctrl_button_mouse
    end

    private

    def update_ctrl_button_mouse
      update_mouse_ctrl_buttons(@base_ui.ctrl, MOUSE_BUTTON_ACTIONS)
      return false
    end

    # Clicking directly activates whatever is under the mouse
    # @return [Boolean] true if a click was handled
    def update_mouse_click
      return false unless Mouse.trigger?(:LEFT)
      return false unless @composition.sync_focus_to_mouse

      activate_current_focus
      return true
    end
  end
end
