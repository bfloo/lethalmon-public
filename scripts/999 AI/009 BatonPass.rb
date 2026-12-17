module Battle
  module AI
    class MoveHeuristicBase
      class BatonPass < MoveHeuristicBase
        # Create a new Baton Pass Heuristic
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
          return ai.scene.logic.move_damage_rng.rand(0.15..0.5) unless ai.scene.logic.can_battler_be_replaced?(user)

          return super
        end
      end
      
      register(:s_baton_pass, BatonPass, 1)
    end
  end
end