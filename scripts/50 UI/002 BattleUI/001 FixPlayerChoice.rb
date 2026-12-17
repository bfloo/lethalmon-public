module BattleUI
  class PlayerChoice < GenericChoice
    class SubChoice < UI::SpriteStack
      # Update the button
      def update
        super
        @item_info.update
        done? ? update_done : update_not_done
      end
    end
  end
end