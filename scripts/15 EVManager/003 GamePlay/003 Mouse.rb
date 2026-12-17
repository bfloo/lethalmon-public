module GamePlay
  class EVManager
    # Actions mapped to ctrl buttons (A=Max, X=Min, Y=Validate, B=Quit)
    MOUSE_BUTTON_ACTIONS = %i[action_a action_x action_y action_b]

    # Update mouse interactions
    # @param moved [Boolean] if the mouse moved during the frame
    # @return [Boolean] if the thing after can update
    def update_mouse(moved)
      return false if update_mouse_wheel
      return false if moved && update_mouse_hover
      return false if update_mouse_click

      return update_ctrl_button_mouse
    end

    private

    # Handle ctrl button clicks (Max, Min, Validate, Quit)
    # @return [false]
    def update_ctrl_button_mouse
      update_mouse_ctrl_buttons(@base_ui.ctrl, MOUSE_BUTTON_ACTIONS)
      return false
    end

    # Handle mouse hover to highlight stat rows only (party slots react on click)
    # @return [Boolean] true if hover changed something
    def update_mouse_hover
      hovered_stat = @composition.find_hovered_stat_index
      if hovered_stat && (hovered_stat != @composition.stat_index || @composition.cursor_mode != :stat)
        play_cursor_se
        @composition.select_stat(hovered_stat)
        return true
      end

      return false
    end

    # Handle mouse clicks on bar, stat rows, and party slots
    # @return [Boolean] true if a click was handled
    def update_mouse_click
      return false unless Mouse.trigger?(:LEFT)

      # Click on bar track: set EV proportionally to click position
      return true if update_mouse_click_bar

      # Click on stat row: select it
      hovered_stat = @composition.find_hovered_stat_index
      if hovered_stat
        @composition.select_stat(hovered_stat) if hovered_stat != @composition.stat_index
        return true
      end

      # Click on party slot: select that Pokemon
      hovered_party = @composition.find_hovered_party_index
      if hovered_party
        if hovered_party != @composition.party_index
          play_cursor_se
          @composition.select_pokemon(hovered_party)
        end

        @composition.select_mode(:party)
        return true
      end

      return false
    end

    # Handle click on the bar track to set EV proportionally
    # @return [Boolean] true if the bar was clicked
    def update_mouse_click_bar
      return false if @composition.cursor_mode != :stat

      target_ev = @composition.bar_mouse_ev
      return false unless target_ev

      play_cursor_se if @composition.assign_ev(target_ev)
      return true
    end

    # Handle mouse wheel to increase/decrease EVs on the selected stat
    # @return [Boolean] true if wheel was used
    def update_mouse_wheel
      return false if Mouse.wheel == 0
      return false if @composition.cursor_mode != :stat

      delta = -Mouse.wheel
      Mouse.wheel = 0
      if delta > 0
        play_cursor_se if @composition.increase_ev(EV_STEP)
      elsif delta < 0
        play_cursor_se if @composition.decrease_ev(EV_STEP)
      end

      return true
    end
  end
end
