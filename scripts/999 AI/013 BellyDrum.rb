module Battle
  module AI
    class MoveHeuristicBase
      # Class describing the heuristic of the move Belly Drum
      class BellyDrum < MoveHeuristicBase
        # Attack stage from which the boost isn't worth the HP cost anymore
        # @return [Integer]
        ATK_STAGE_THRESHOLD = 3
        # HP rate from which the move is too risky to use (the move fails below half the HP)
        # @return [Float]
        HP_RATE_THRESHOLD = 0.6

        # Create a new Belly Drum Heuristic
        def initialize
          super(true, false, true)
        end

        # Compute the heuristic
        # @param move [Battle::Move]
        # @param user [PFM::PokemonBattler]
        # @param target [PFM::PokemonBattler]
        # @param ai [Battle::AI::Base]
        # @return [Float]
        def compute(move, user, target, ai)
          return ai.scene.logic.move_damage_rng.rand(0.15..0.5) if user.atk_stage >= ATK_STAGE_THRESHOLD
          return ai.scene.logic.move_damage_rng.rand(0.15..0.5) if user.hp_rate <= HP_RATE_THRESHOLD

          return super
        end
      end

      register(:s_bellydrum, BellyDrum, 1)
    end
  end
end
