module Battle
  class Logic
    # Handler responsive of answering properly item changes requests
    class ItemChangeHandler < ChangeHandlerBase
      # Function that checks if the Pokemon can give its item to a target
      # @param giver [PFM::PokemonBattler]
      # @param target [PFM::PokemonBattler]
      # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
      # @return [Boolean]
      def can_give_item?(giver, target, launcher = giver)
        return false unless can_lose_item?(giver, launcher)
        return false if target.hold_item?(target.battle_item_db_symbol)
        return false unless target.battle_item_db_symbol == :__undef__
        return false if PROTECTED_POKEMON_ITEMS.keys.include?(target.db_symbol)
        return false if target.dead?

        return true
      end
    end
  end
end
