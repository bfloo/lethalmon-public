module Battle
  module AI
    class MoveHeuristicBase
      class FakeOut < MoveHeuristicBase
        # Create a new Fake Out Heuristic
        def initialize
          super(false, true, true)
        end

        # Compute the heuristic
        # @param move [Battle::Move]
        # @param user [PFM::PokemonBattler]
        # @param target [PFM::PokemonBattler]
        # @param ai [Battle::AI::Base]
        # @return [Float]
        def compute(move, user, target, ai)
          return ai.scene.logic.move_damage_rng.rand(0.15..0.5) if user.turn_count > 1

          return super * ai.scene.logic.move_damage_rng.rand(2.0..3.0)
        end
      end

      register(:s_fake_out, FakeOut, 1)
    end
  end
end