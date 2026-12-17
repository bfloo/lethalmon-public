module Battle
  module Effects
    class Ability
      class SapSipper < Ability
        # Function called when we try to check if the target evades the move
        # @param user [PFM::PokemonBattler]
        # @param target [PFM::PokemonBattler] expected target
        # @param move [Battle::Move]
        # @return [Boolean] if the target is evading the move
        def on_move_prevention_target(user, target, move)
          return false if user == target
          return false if target != @target
          return false unless move.type_grass? && move.db_symbol != :aromatherapy
          return false unless user.can_be_lowered_or_canceled?

          move.scene.visual.show_ability(target)
          move.logic.stat_change_handler.stat_change_with_process(:atk, 1, target, user, move)
          return true
        end
      end
      register(:sap_sipper, SapSipper)
    end
  end
end

module Battle
  module Effects
    class Ability
      class VoltAbsorb < Ability
        # Function called when we try to check if the effect changes the definitive priority of the move
        # @param user [PFM::PokemonBattler]
        # @param target [PFM::PokemonBattler]
        # @param move [Battle::Move]
        # @return [Boolean] if the target is immune to the move
        def on_move_prevention_target(user, target, move)
          return false if user == target
          return false if target != @target || @target.effects.has?(:heal_block)
          return false unless move && check_move_type?(move)
          return false unless user&.can_be_lowered_or_canceled?

          move.scene.visual.show_ability(target)
          move.scene.visual.wait_for_animation
          move.logic.damage_handler.heal(target, target.max_hp / factor)

          return true
        end
      end
    end
  end
end