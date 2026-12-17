# Perish Song must fail when a target already carries its effect, including when the move is
# relaunched by Copycat.
#
# PSDK's own guard normally covers this: Battle::Move::PerishSong#move_usable_by_user refuses to
# launch if a target already has the effect. But moves that relaunch another move (Copycat and
# Mirror Move in 300 MirrorMove.rb, plus Assist, Nature Power and Sleep Talk) install a singleton
# method that overrides move_usable_by_user to always return true, bypassing the guard entirely.
# Without this fix, a Perish Song relaunched through Copycat stacks a duplicate :perish_song
# effect on every target. Both effects share the same @counter and decrement in parallel, so the
# duplication is invisible in the countdown itself — only the message log shows it happening
# twice per turn.
#
# The fix cannot hook move_usable_by_user directly: a singleton method always takes priority over
# a module prepended on the class, so intercepting it there has no effect on the duplicated
# instance. It hooks proceed_internal_precheck instead, the method that calls
# move_usable_by_user (122 Procedure Precheck.rb) and runs before play_animation, so the move
# fails cleanly without playing its animation. It mirrors PSDK's own failure path
# (show_usage_failure then handle_unusable_by_user) including the any? semantics: one target
# already carrying the effect fails the whole move. Filtering targets later, inside deal_effect,
# would silently do nothing after the animation already played instead of showing a failure.
#
# The normal, non-Copycat case is unaffected: this check runs before move_usable_by_user and
# produces the same result, without a duplicate message.
module Battle
  class Move
    class PerishSong
      module NoStacking
        # @param user [PFM::PokemonBattler] move user
        # @param targets [Array<PFM::PokemonBattler>] expected targets
        # @return [Array<PFM::PokemonBattler>, nil] the retained targets, or nil if the move fails
        def proceed_internal_precheck(user, targets)
          if targets.any? { |target| target.effects.has?(:perish_song) } || user.effects.has?(:perish_song)
            show_usage_failure(user)
            return handle_unusable_by_user(user, targets)
          end

          super
        end
      end
      prepend NoStacking
    end
  end
end
