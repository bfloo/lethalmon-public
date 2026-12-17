module GamePlay
  class Party_Menu
    # Action when A is pressed and the mode is menu
    # @note Full-method override of pokemonsdk's Party_Menu Input.rb#action_A_menu (:choose_move_item branch),
    #   removing the `return play_buzzer_se if @team_buttons[@index].data.item_holding == 0` guard so the
    #   player can start an item switch by first selecting a Pokemon slot that doesn't hold an item.
    def action_A_menu
      case @intern_mode
      when :choose_move_pokemon
        action_move_current_pokemon
      when :choose_move_item
        @team_buttons[@move = @index].selected = true
        @intern_mode = :move_item
        @base_ui.show_win_text(text_get(23, 22))
      when :move_pokemon
        process_switch
      when :move_item
        process_item_switch
      else
        play_decision_se
        return show_choice
      end
      play_decision_se
    end
  end
end
