# Bestow and Sketch must not crash when they have no target left.
#
# Move#proceed_internal_precheck calls move_usable_by_user before checking that a target is still there.
# Bestow and Sketch read targets.first without testing it, unlike Mimic and After You: when the target
# fainted earlier in the turn (recoil, Life Orb, Rocky Helmet...), targets is empty and the battle raised
# NoMethodError (undefined method `battle_item_db_symbol' / `move_history' for nil).
#
# Same rule as Mimic and After You: no target -> "But it failed!".
module Battle
  class Move
    class Bestow < Move
      private

      # Function that tests if the user is able to use the move
      # @param user [PFM::PokemonBattler] user of the move
      # @param targets [Array<PFM::PokemonBattler>] expected targets
      # @note Thing that prevents the move from being used should be defined by :move_prevention_user Hook
      # @return [Boolean] if the procedure can continue
      def move_usable_by_user(user, targets)
        return false unless super

        return show_usage_failure(user) && false if targets.empty? || !logic.item_change_handler.can_give_item?(user, targets.first)

        return true
      end
    end

    class Sketch < Move
      private

      # Function that tests if the user is able to use the move
      # @param user [PFM::PokemonBattler] user of the move
      # @param targets [Array<PFM::PokemonBattler>] expected targets
      # @note Thing that prevents the move from being used should be defined by :move_prevention_user Hook
      # @return [Boolean] if the procedure can continue
      def move_usable_by_user(user, targets)
        return false unless super

        if targets.empty? || targets.first.move_history.empty? || !user.moveset.include?(self) || user.transform
          show_usage_failure(user)
          return false
        end

        return true
      end
    end
  end
end
