module Battle
  module AI
    class MoveHeuristicBase
      module ImmunityAbilityHeuristic
        ABSORPTION_ABILITIES = {
          volt_absorb: :type_electric?,
          motor_drive: :type_electric?,
          water_absorb: :type_water?,
          storm_drain: :type_water?,
          earth_eater: :type_ground?,
          sap_sipper: :type_grass?,
          flash_fire: :type_fire?,
          lightning_rod: :type_electric?,
          dry_skin: :type_water?,
        }

        def compute(move, user, target, ai)
          return super unless ABSORPTION_ABILITIES.any? { |ability, type_check| target.has_ability?(ability) && move.send(type_check) }
          return super * ai.scene.logic.move_damage_rng.rand(0.2..0.4)
        end
      end
      prepend ImmunityAbilityHeuristic
    end
  end
end