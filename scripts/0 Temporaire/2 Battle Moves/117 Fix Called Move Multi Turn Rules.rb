# Restores multi-turn move state (recharge, two-turn charge, lock-in) for moves relaunched by
# another move: Copycat, Mirror Move, Assist, Sleep Talk and Nature Power.
#
# PSDK models a recharge turn as a forced relaunch of the same move: the move's own deal_effect
# (e.g. Reload#deal_effect) sets a ForceNextMoveBase that replays it next turn, and it's the
# move's own move_usable_by_user that fails that forced turn to show "X must recharge!"
# (300 Reload.rb). A normal Hyper Beam works exactly this way.
#
# The five relaunching moves install a singleton method on the copied move instance that
# overrides move_usable_by_user to always return true, and the relaunched move keeps that
# singleton method for all of its own following turns, not just its initial launch:
#
#     # 300 MirrorMove.rb (Copycat and Mirror Move), same pattern in 300 Assist.rb,
#     # 300 SleepTalk.rb and 300 NaturePower.rb
#     def move.move_usable_by_user(user, targets)
#       return true          # true on launch, but also true on the recharge turn
#     end
#
# So on its recharge turn, the relaunched Hyper Beam is judged usable, hits again, re-arms its
# own ForceNextMoveBase, and the loop never closes. Metronome is unaffected: it installs no
# singleton method (300 Metronome.rb) and recharges normally. The same mechanism breaks every
# multi-turn move relaunched this way: recharge moves (Hyper Beam, Giga Impact, Blast Burn...),
# two-turn moves (Solar Beam, Fly...), and lock-in moves (Outrage, Rollout, Uproar) — all of them
# store self in their effect and call back into move_usable_by_user on their following turns.
#
# The bypass only makes sense on the initial launch, since that's what lets Copycat play a move
# its user couldn't otherwise choose. This restricts it to the first call: subsequent calls,
# i.e. the turns forced by ForceNextMove, fall through to the move class's real guard.
#
# Hook point: use_another_move (120 Procedure.rb), the common path for all five relaunching
# moves, called after the singleton method is installed, so it can be safely wrapped. Hooking
# move_usable_by_user directly would not work: a singleton method always takes priority over a
# module prepended on the class (see 116 Fix PerishSong Stacking.rb).
#
# The initial launch is unchanged: the first call still always returns true without consuming
# PP. Only the forced follow-up turns change behavior. This matches the intended rule: a call
# move executes the copied move with all of its own effects on the user, recharge turn included —
# the same behavior Metronome already has, and how Showdown's useMove works.
module Battle
  class Move
    module CalledMoveKeepsItsOwnRules
      private

      # @param move [Battle::Move] relaunched move, already carrying (or not) its relauncher's bypass
      # @param user [PFM::PokemonBattler] user of the relaunching move
      def use_another_move(move, user, target_bank = nil, target_position = nil)
        restrict_usability_bypass_to_first_use(move)

        super
      end

      # Restricts the relauncher's `def move.move_usable_by_user; return true; end` to the launch
      # call only, letting the move's own class take back over on every following call.
      # @param move [Battle::Move]
      def restrict_usability_bypass_to_first_use(move)
        return unless move.singleton_methods(false).include?(:move_usable_by_user)

        move.define_singleton_method(:move_usable_by_user) do |usr, targets|
          next super(usr, targets) if @called_move_already_launched

          @called_move_already_launched = true
          next true
        end
      end
    end
    prepend CalledMoveKeepsItsOwnRules
  end
end
