module Battle
  class Move
    # Class managing Rapid Spin move
    class RapidSpin < BasicWithSuccessfulEffect
      private

      # Function that deals the stat to the pokemon
      # @param user [PFM::PokemonBattler] user of the move
      # @param actual_targets [Array<PFM::PokemonBattler>] targets that will be affected by the move
      def deal_stats(user, actual_targets)
        super(user, [user])
      end
    end
  end
end