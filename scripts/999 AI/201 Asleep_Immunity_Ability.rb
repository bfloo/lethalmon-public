module Battle
  module AI
    class MoveHeuristicBase
      module AsleepImmunityHeuristic
        ASLEEP_IMMUNITY_ABILITIES = [
          :dark_void,
          :grass_whistle,
          :hypnosis,
          :lovely_kiss,
          :relic_song,
          :sing,
          :sleep_powder,
          :spore
        ]

        def compute(move, user, target, ai)
          return super unless ASLEEP_IMMUNITY_ABILITIES.include?(move.db_symbol)

          return super * ai.scene.logic.move_damage_rng.rand(0.2..0.4) if target.has_ability?(:insomnia) || target.has_ability?(:vital_spirit) || target.has_ability?(:sweet_veil) || target.has_ability?(:comatose)
          return super
        end
      end
      prepend AsleepImmunityHeuristic
    end
  end
end