module Battle
  module AI
    class MoveHeuristicBase
      class LastResort < MoveHeuristicBase
        # Create a new Last Resort Heuristic
        def initialize
          super(false, false, true)
        end
        
        # Compute the heuristic
        # @param move [Battle::Move]
        # @param user [PFM::PokemonBattler]
        # @param target [PFM::PokemonBattler]
        # @param ai [Battle::AI::Base]
        # @return [Float]
        def compute(move, user, target, ai)
          return ai.scene.logic.move_damage_rng.rand(0.15..0.5) if user.moveset.size == 1
          return ai.scene.logic.move_damage_rng.rand(0.15..0.5) unless move.send(:all_other_move_used?, user)
          
          return super
        end
      end
      register(:s_last_resort, LastResort, 1)
    end
  end
end