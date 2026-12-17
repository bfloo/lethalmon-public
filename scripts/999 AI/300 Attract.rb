module Battle
  module AI
    class MoveHeuristicBase
      class Attract < MoveHeuristicBase
        # Create a new Fake Out Heuristic
        def initialize
          super(false, true, true)
        end

        # Test if the target is immune
        # @param user [PFM::PokemonBattler]
        # @param target [PFM::PokemonBattler]
        # @return [Boolean]
        def target_immune?(user, target, move)
          return true unless user.gender * target.gender == 2
          return true if target.effects.has?(:attract)
          return true if target.has_ability?(:oblivious)

          return true if move.send(:prankster_immunity?, user, target)

          return false
        end

        # Compute the heuristic
        # @param move [Battle::Move]
        # @param user [PFM::PokemonBattler]
        # @param target [PFM::PokemonBattler]
        # @param ai [Battle::AI::Base]
        # @return [Float]
        def compute(move, user, target, ai)
          return ai.scene.logic.move_damage_rng.rand(0.15..0.5) if target_immune?(user, target, move)

          return super
        end
      end

      register(:s_attract, Attract, 1)
    end
  end
end