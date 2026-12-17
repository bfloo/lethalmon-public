module Battle
  class Visual
    # Set the state info
    # @param state [Symbol] kind of state (:choice, :move, :move_animation)
    # @param pokemon [Array<PFM::PokemonBattler>] optional list of Pokemon to show (move)
    def set_info_state(state, pokemon = nil)
      if state == :choice
        show_info_bars(bank: 1)
        show_info_bars(bank: 0)
        show_team_info
      elsif state == :move
        show_info_bars(bank: 1)
        show_info_bars(bank: 0)
        pokemon&.each { |target| show_info_bar(target) }
      elsif state == :move_animation
        hide_info_bars
        hide_team_info
      end
    end
  end
end

module BattleUI
  class PlayerChoice < GenericChoice
    include UI
    include PlayerChoiceAbstraction
    class SubChoice < UI::SpriteStack
      def action_b
        @item_info.hide
        @choice.show
        #@scene.visual.hide_info_bars(bank: 0) unless @bar_visibility
        play_cancel_se
      end
      def action_y
      end
      def reset
        @item_info.visible = false
        @bar_visibility = false
        @last_item_button&.refresh
      end
    end
  end
end