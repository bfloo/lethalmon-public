module PFM
  class Pokedex
    # Ramène toute forme transitoire à sa forme de base avant enregistrement.
    module TransientFormGuard
      # Mark a creature as seen
      # @param db_symbol [Symbol] db_symbol of the Creature in the database
      # @param form [Integer] the specific form of the Creature
      # @param forced [Boolean] if the Creature is marked seen even if the Pokedex is disabled
      #                         (Giving Creature before givin the Pokedex).
      def mark_seen(db_symbol, form = 0, forced: false)
        super(db_symbol, storable_form(db_symbol, form), forced: forced)
      end

      # Mark a Creature as captured
      # @param db_symbol [Symbol] db_symbol of the Creature in the database
      # @param form [Integer] the specific form of the Creature
      def mark_captured(db_symbol, form = 0)
        super(db_symbol, storable_form(db_symbol, form))
      end

      # Has the player caught this Creature
      # @param db_symbol [Symbol] db_symbol of the Creature in the database
      # @param form [Integer] the specific form of the Creature
      # @return [Boolean]
      def creature_caught?(db_symbol, form = false)
        return super(db_symbol, form) unless form

        super(db_symbol, storable_form(db_symbol, form))
      end

      # Has the player seen a Creature
      # @param db_symbol [Symbol] db_symbol of the Creature in the database
      # @return [Boolean]
      def creature_seen?(db_symbol, form = false)
        return super(db_symbol, form) unless form

        super(db_symbol, storable_form(db_symbol, form))
      end

      private

      # Forme sous laquelle une créature doit être stockée.
      # @param db_symbol [Integer, Symbol]
      # @param form [Integer]
      # @return [Integer]
      def storable_form(db_symbol, form)
        return PokedexFormNormalization.base_form_for(resolve_db_symbol(db_symbol), form)
      end
    end

    prepend TransientFormGuard
  end
end
