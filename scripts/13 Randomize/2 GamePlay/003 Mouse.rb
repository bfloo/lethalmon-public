module GamePlay
  class ChooseStarter
    # List of actions the mouse can perform with ctrl buttons
    MOUSE_BUTTON_ACTIONS = [:action_a, nil, nil, :action_b]

    # Update the mouse interactions
    # @param moved [Boolean] if the mouse moved during the frame
    # @return [Boolean] if the thing after can update
    def update_mouse(moved)
      return false if moved && update_mouse_hover
      return false if update_mouse_click

      return update_ctrl_button_mouse
    end

    private

    # Update the ctrl button mouse interactions
    # @return [false]
    def update_ctrl_button_mouse
      update_mouse_ctrl_buttons(@base_ui.ctrl, MOUSE_BUTTON_ACTIONS)
      return false
    end

    # Detect mouse hover on eggs and update selection
    # @return [Boolean] true if hover changed the selection
    def update_mouse_hover
      hovered_index = @composition.find_hovered_egg_index
      return false if hovered_index.nil?
      return false if hovered_index == @composition.selected_index

      update_selection_from_mouse(hovered_index)
      play_cursor_se
      @composition.selected_index = grid_index
      return true
    end

    # Detect mouse click on eggs
    # @return [Boolean] true if a click was handled
    def update_mouse_click
      return false unless Mouse.trigger?(:LEFT)

      clicked_index = @composition.find_hovered_egg_index
      return false if clicked_index.nil?

      if clicked_index == @composition.selected_index
        action_a
      else
        update_selection_from_mouse(clicked_index)
        play_cursor_se
        @composition.selected_index = grid_index
      end
      return true
    end

    # Convert a 1D egg index to @row/@col
    # @param index [Integer] the 1D egg index
    def update_selection_from_mouse(index)
      @row = index / EGG_COLS
      @col = index % EGG_COLS
    end
  end
end
