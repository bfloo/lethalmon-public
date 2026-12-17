# Shipped with the Run & Bun AI pack (originally "7 Battle System/500 EffectsRewritten/510 Definitive Type Immunity.rb").
# Generalises 149 Fix Type Change Ability Immunities to every immunity hook (Motor Drive, Flash Fire, Sap Sipper,
# Well-Baked Body, primal weathers...). The Run & Bun AI (800 RunAndBun IA/010) also relies on with_definitive_type
# to evaluate those hooks with the right user.
module Battle
  class Move
    # While the target immunity hooks are evaluated, type checks (type_fire?, type_electric?...) use the definitive type
    # of the move, so a move whose type is changed by its user (Normalize, Refrigerate, Galvanize, Liquid Voice,
    # Electrify...) triggers the right immunities (Volt Absorb, Flash Fire, Sap Sipper, Lightning Rod, primal weathers...)
    module DefinitiveTypeImmunity
      # Evaluate the block with type checks based on the definitive type of the move
      # @param user [PFM::PokemonBattler] user of the move
      # @param target [PFM::PokemonBattler] target of the move
      def with_definitive_type(user, target)
        previous_context = @definitive_type_context
        @definitive_type_context = [user, target]
        yield
      ensure
        @definitive_type_context = previous_context
      end

      def type?(type_id)
        context = @definitive_type_context
        return super unless context

        # The on_move_type_change hooks may check the type of the move themselves: they get the raw type
        @definitive_type_context = nil
        definitive_types(*context).include?(type_id)
      ensure
        @definitive_type_context = context
      end

      def move_blocked_by_target?(user, target)
        with_definitive_type(user, target) { super }
      end

      private

      def ability_immunity?(user, target)
        with_definitive_type(user, target) { super }
      end
    end
    prepend DefinitiveTypeImmunity
  end

  class Logic
    class DamageHandler
      # Damage prevention hooks (Flash Fire, Motor Drive, Lightning Rod...) see the definitive type of the move
      module DefinitiveTypeImmunity
        def damage_appliable(hp, target, launcher = nil, skill = nil)
          return super unless launcher && skill.is_a?(Battle::Move)

          skill.with_definitive_type(launcher, target) { super }
        end
      end
      prepend DefinitiveTypeImmunity
    end
  end
end
