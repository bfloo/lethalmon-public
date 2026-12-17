module PFM
  class GameState
    # Conversion des pas en temps tant que le timer de donjon tourne
    module DungeonTimerStepConversion
      # Pas marché : ignoré
      def steps_dungeon
        return if DungeonTimer.active?

        super
      end

      # Pas facturé par un autre système : converti en temps
      def apply_dungeon_step
        return DungeonTimer.charge_steps(1) if DungeonTimer.active?

        super
      end

      # @param count [Integer]
      # @return [Boolean]
      def dungeon_steps_affordable?(count)
        return DungeonTimer.remaining > DungeonTimer.steps_to_seconds(count) if DungeonTimer.active?

        super
      end

      # @param count [Integer]
      def charge_dungeon_steps(count)
        return DungeonTimer.charge_steps(count) if DungeonTimer.active?

        super
      end

      # Pas de rencontre en marchant
      def battle_starting_update
        return if DungeonTimer.active?

        super
      end
    end

    prepend DungeonTimerStepConversion
  end
end
