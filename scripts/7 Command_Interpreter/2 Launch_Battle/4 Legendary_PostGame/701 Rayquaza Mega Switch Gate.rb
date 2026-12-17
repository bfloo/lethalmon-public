# The player's Rayquaza can only Mega Evolve (Dragon Ascent, see PSDK's PFM::Pokemon#can_mega_evolve?)
# once switch Yuki::Sw::RAYQUAZA_CAN_MEGA (203) is ON — set by an event.
# Only the player's own Rayquaza is gated (in battle: its battler comes from the party; in a contest:
# it's in the party): trainers' Rayquaza keep PSDK's normal rule, and the Rayquaza boss Mega Evolves
# through PFM::Pokemon#boss_mega_evolve, which never goes through this check.
module PFM
  class Pokemon
    module RayquazaMegaSwitchGate
      # Check if the Pokemon can Mega Evolve
      # @return [Integer, false] form index if the Pokemon can mega evolve, false otherwise
      def can_mega_evolve?
        return false if db_symbol == :rayquaza && player_owned_for_mega? && !$game_switches[Yuki::Sw::RAYQUAZA_CAN_MEGA]

        return super
      end

      private

      # Whether this Pokemon belongs to the player's party
      # @return [Boolean]
      def player_owned_for_mega?
        return from_party? if is_a?(PFM::PokemonBattler)

        return $actors.include?(self)
      end
    end

    prepend RayquazaMegaSwitchGate
  end
end
