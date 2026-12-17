module Battle
  module Effects
    class Item
      # Class describing Gems item effects
      class Gems < Item

        def mod3_multiplier(user, target, move)
          return super unless usable_gem?(user, target, move)
          return MULTIPLIERS[db_symbol] if @logic.simulating_move_choice

          unless user.item_consumed
            @logic.scene.visual.show_item(user)
            user.item_consumed = true
          end
          @logic.item_change_handler.change_item(:none, true, user)
          return MULTIPLIERS[db_symbol]
        end
      end
    end
  end
end