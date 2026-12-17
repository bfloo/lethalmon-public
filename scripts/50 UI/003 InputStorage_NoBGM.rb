module GamePlay
  class PokemonStorage
    # When the player press B we quit the computer
    def action_b
      if @moving_pokemon
        play_decision_se
        @selection.clear
        @base_ui.hide_win_text
        refresh
        @moving_pokemon = false
      elsif @mode_handler.selection_mode != :detailed
        if @selection.empty?
          play_buzzer_se
        else
          play_decision_se
          @selection.clear
          refresh
        end
      elsif can_leave_storage?
        @running = false
      else
        display_message_and_wait(text_get(33, 88), 1)
      end
    end
  end
end