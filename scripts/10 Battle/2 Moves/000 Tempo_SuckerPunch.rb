module Battle
  class Move
    class SuckerPunch < Basic
      # Function that tests if the user is able to use the move
      # @param user [PFM::PokemonBattler] user of the move
      # @param targets [Array<PFM::PokemonBattler>] expected targets
      # @note Thing that prevents the move from being used should be defined by :move_prevention_user Hook
      # @return [Boolean] if the procedure can continue
      def move_usable_by_user(user, targets)
        return false unless super

        if targets.all? { |target| !valid_sucker_punch_target?(user, target) }
          return show_usage_failure(user) && false
        end

        return true
      end

      def valid_sucker_punch_target?(user, target)
        return false if logic.battler_attacks_after?(user, target)
        return false if target_move_is_status_move?(target)
        return false if target_is_recharging?(target)
        return true
      end

      # During the recharge turn PSDK replays the Reload move (Hyper Beam, Giga Impact...) through
      # ForceNextMoveBase, so the queued action looks like a damaging move although the target won't attack
      def target_is_recharging?(target)
        move = logic.attack_action_of(target)&.move
        return move.is_a?(Reload) && target.effects.has?(:force_next_move_base)
      end
    end
  end
end