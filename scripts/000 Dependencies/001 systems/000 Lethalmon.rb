module Lethalmon
  $choice_window_class = nil

  class ChoiceWindow < Yuki::ChoiceWindow
    # Generates a choice window for the message system, positioning it relative to the given message window.
    #
    # @param window [Window] The message window to which the choice window should be attached.
    # @return [ChoiceWindow] The newly created and positioned choice window.
    #
    # The method creates a new choice window using the current choices from `$game_temp.choices` and the viewport of the given window.
    # It sets the z-order so the choice window appears above the message window.
    # The position of the choice window is determined based on the message position:
    # - If `$game_system.message_position == 2`, the choice window appears above the message window.
    # - Otherwise, it appears below the message window.
    # The viewport's z-order is sorted after positioning.
    def self.generate_for_message(window)
      puts "Generating choice window for message system"
      choice_window = new(nil, $game_temp.choices, window.viewport)
      choice_window.z = window.z + 1
      choice_window.set_position(choice_window.default_horizontal_margin, choice_window.default_vertical_margin)
      choice_window.x = window.x + window.width - choice_window.width
      if $game_system.message_position == 2
        choice_window.y = window.y - choice_window.height - choice_window.default_vertical_margin
      else
        choice_window.y = window.y + window.height + choice_window.default_vertical_margin
      end
      window.viewport.sort_z
      return choice_window
    end
  end
end