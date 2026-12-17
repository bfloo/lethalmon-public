# Aura Wheel must not crash when its user is not a registered valid user (Morpeko).
#
# Battle::Move::AuraWheel#definitive_types reads VALID_USER[user.db_symbol][user.form] without any
# guard, so it raises NoMethodError (undefined method `[]' for nil) as soon as any other creature
# knows the move. move_usable_by_user does refuse non-Morpeko users, but definitive_types is called
# well before that check: the AI evaluates every known move through move_effectiveness, and damage
# previews, Transform, Mimic, Sketch or Copycat can reach it too. With the Randomizer handing out
# random movesets, any wild or trainer creature that learned Aura Wheel crashes the battle on the
# AI turn. Removing the move from the Randomizer pool would not fix runs already started, where
# the move is stored in the save.
#
# For an unregistered user, the move now falls back to Battle::Move#definitive_types, i.e. its own
# Studio type (Electric) with the usual type-changing effects applied. The move still fails when
# used by a non-Morpeko, exactly like in the official games; only the crash is gone.
module Battle
  class Move
    class AuraWheel
      module InvalidUserFallback
        # @param user [PFM::PokemonBattler] user of the move
        # @param target [PFM::PokemonBattler] target of the move
        # @return [Array<Integer>] list of types of the move
        def definitive_types(user, target)
          return super if VALID_USER[user.db_symbol]

          return Move.instance_method(:definitive_types).bind(self).call(user, target)
        end
      end
      prepend InvalidUserFallback
    end
  end
end
