# Yuki::ChoiceWindow.generate_for_message reads $game_switches, which only exists once a game is
# loaded. F1 opens GamePlay::KeyBinding from any scene, the title screen included, and its Y action
# ("reset to default") asks for confirmation through a message with choices: pressing Y there
# crashes with NoMethodError (`[]' for nil).
#
# Fix: without a loaded game, the MSG_ChoiceOnTop switch simply counts as off.
module Yuki
  class ChoiceWindow
    # Function that creates a new ChoiceWindow for the message system
    # @param window [Window] a window that has the right window_builder (to calculate the width)
    # @return [ChoiceWindow] the choice window.
    def self.generate_for_message(window)
      choice_window = new(nil, $game_temp.choices, window.viewport)
      choice_window.z = window.z + 1
      if $game_switches && $game_switches[::Yuki::Sw::MSG_ChoiceOnTop]
        choice_window.set_position(choice_window.default_horizontal_margin, choice_window.default_vertical_margin)
      else
        choice_window.x = window.x + window.width - choice_window.width
        if $game_system.message_position == 2
          choice_window.y = window.y - choice_window.height - choice_window.default_vertical_margin
        else
          choice_window.y = window.y + window.height + choice_window.default_vertical_margin
        end
      end
      window.viewport.sort_z
      return choice_window
    end
  end
end
