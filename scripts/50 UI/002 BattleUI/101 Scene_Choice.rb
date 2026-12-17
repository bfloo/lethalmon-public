module Battle
  class Scene
    # Method that asks the item to use
    def item_choice
      user = @logic.battler(0, @player_actions.size)
      return @next_update = :player_action_choice if !can_use_item?
      item_wrapper = @visual.show_item_choice
      bag = user.bag

      if item_wrapper
        return if special_item_choice_action(item_wrapper)

        # The player made a choice we store the action and we check if he can make other choices
        @player_actions << Actions::Item.new(self, item_wrapper, bag, user)

        if item_wrapper.item.is_limited
          bag.remove_item(item_wrapper.item.db_symbol, 1)
          @logic.player_processing_item << item_wrapper.item
        end

        log_debug("Action : #{@player_actions.last}") if debug? # To prevent useless overhead outside debug
        @next_update = can_player_make_another_action_choice? ? :player_action_choice : :trigger_all_AI
      else
        # If the player canceled we return to the player action
        @next_update = :player_action_choice
      end
    end

    def can_use_item?
      return true unless $game_temp.trainer_battle
      return true unless $game_switches[Yuki::Sw::HARDCORE_MODE]
      return play_buzzer_se && false
    end
  end
end