module Battle
  module Effects
    class Ability
      # Class managing Power of Alchemy / Receiver abilities
      class PowerOfAlchemy < Ability
        # Function called after damages were applied and when target died (post_damage_death)
        # @param handler [Battle::Logic::DamageHandler]
        # @param hp [Integer] number of hp (damage) dealt
        # @param target [PFM::PokemonBattler]
        # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
        # @param skill [Battle::Move, nil] Potential move used
        def on_post_damage_death(handler, hp, target, launcher, skill)
          return if target.bank != @target.bank || target == @target
          return unless handler.logic.ability_change_handler.can_change_ability?(@target, target)
          return unless handler.logic.can_battle_continue?

          handler.logic.ability_change_handler.apply_ability_change(@target, target.battle_ability_db_symbol, target) do
            post_ability_change_message(@target, target)
          end
        end
      end
    end
  end
end
