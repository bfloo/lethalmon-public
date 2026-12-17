module Battle
  module AI
    class MoveHeuristicBase
      module PowderMovesHeuristic
        def compute(move, user, target, ai)
          return super unless move.powder?
          return super unless target.type_grass? || target.has_ability?(:overcoat)

          return ai.scene.logic.move_damage_rng.rand(0.15..0.3)
        end
      end
    prepend PowderMovesHeuristic
    end
  end
end