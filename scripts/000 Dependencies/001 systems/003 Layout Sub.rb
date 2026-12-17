module UI
  module Message
    module Layout
      # Generates a choice window for message display.
      # If the global variable `$choice_window_class` is `nil`, it uses `Yuki::ChoiceWindow` to generate the window.
      # Otherwise, it uses the class specified in `Lethalmon::ChoiceWindow` to generate the window.
      # The generated choice window is assigned to the instance variable `@choice_window`.
      def generate_choice_window
        if $choice_window_class.nil?
          @choice_window = Yuki::ChoiceWindow.generate_for_message(self)
        else
          @choice_window = $choice_window_class.generate_for_message(self)
        end
      end
    end

    module WaitUserInput

      # Wait for the user to press enter before moving forward
      def update_wait_input
        return if update_wait_input_skip

        self.pause = true
        if interacting? || Input.trigger?(:B)
          play_cursor_se
          terminate_message
        elsif update_wait_input_auto_skip || panel_skip?
          terminate_message
        end
      end
      # Show the Input Number Window
      # @return [Boolean] if the update function skips
      def update_input_number
        generate_input_number_window unless @input_number_window
        @input_number_window.update if can_sub_window_be_updated?
        # Validate
        if interacting?
          play_decision_se
          $game_variables[$game_temp.num_input_variable_id] = @input_number_window.number
          $game_map.need_refresh = true
          @input_number_window.dispose
          @input_number_window = nil
          terminate_message
        # Cancel
        elsif cancelling?
          play_cancel_se
          $game_variables[$game_temp.num_input_variable_id] = 0
          $game_map.need_refresh = true
          @input_number_window.dispose
          @input_number_window = nil
          terminate_message
        end
      end
      # Show the choice during update
      # @return [Boolean] if the update function skips
      def update_choice
        generate_choice_window unless @choice_window
        @choice_window.update if can_sub_window_be_updated?
        # Cancelation
        if $game_temp.choice_cancel_type > 0 && cancelling?
          play_cancel_se
          $game_temp.choice_proc.call($game_temp.choice_cancel_type - 1)
        # Validation
        elsif @choice_window.validated?
          play_decision_se
          $game_temp.choice_proc.call(@choice_window.index)
        else
          return # If none of the condition were ok, we just don't terminate the message
        end
        terminate_message
        @choice_window.dispose
        @choice_window = nil
      end
    end
  end
end
