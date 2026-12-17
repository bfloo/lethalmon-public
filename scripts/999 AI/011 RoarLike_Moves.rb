module Battle
  module AI
    class MoveHeuristicBase
      class RoarLike_Moves < MoveHeuristicBase
        # Create a new Roar-like Heuristic
        def initialize
          super(true, true, true)
        end

        # Compute the heuristic
        # @param move [Battle::Move]
        # @param user [PFM::PokemonBattler]
        # @param target [PFM::PokemonBattler]
        # @param ai [Battle::AI::Base]
        # @return [Float]
        def compute(move, user, target, ai)
          return ai.scene.logic.move_damage_rng.rand(0.15..0.5) unless ai.scene.logic.can_battler_be_replaced?(target)

          return super
        end
      end

      register(:s_roar, RoarLike_Moves, 1)
    end
  end
end