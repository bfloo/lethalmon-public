module Battle
  module AI
    class MoveHeuristicBase
      module StatusImmunityHeuristic
        STATUS_IMMUNITY = {
          type_poison?: [:toxic, :poison_gas, :poison_powder],
          type_steel?: [:toxic, :poison_gas, :poison_powder],
          type_ground?: [:thunder_wave],
          type_fire?: [:will_o_wisp],
          type_electric?: [:thunder_wave, :glare]
        }

        def compute(move, user, target, ai)
          return super unless STATUS_IMMUNITY.values.flatten.include?(move.db_symbol)

          immune_checks = STATUS_IMMUNITY.select { |_, moves| moves.include?(move.db_symbol) }
          return super * ai.scene.logic.move_damage_rng.rand(0.2..0.4) if immune_checks.any? { |type_check, _| target.send(type_check) }

          return super
        end
      end
      prepend StatusImmunityHeuristic
    end
  end
end