module Battle
  module AI
    class MoveHeuristicBase
      module PriorityMovesHeuristic
        def compute(move, user, target, ai)
          return super unless move.priority(user) > 0 && !move.status?

          effectiveness = move.calc_stab(user, move.definitive_types(user, target)) * move.type_modifier(user, target)
          return super * ai.scene.logic.move_damage_rng.rand(0.1..0.2) if effectiveness == 0
          return super * ai.scene.logic.move_damage_rng.rand(1.3..1.6) if target.hp_rate <= 0.15

          return super
        end
      end
      prepend PriorityMovesHeuristic
    end
  end
end