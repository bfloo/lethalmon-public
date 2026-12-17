# Fusion Flare / Fusion Bolt must not crash when attack orders are not known yet.
#
# Battle::Move::FusionFlare#boosted_move? compares user.attack_order with other.attack_order
# without any guard. attack_order is only an Integer for battlers that act this turn: it is nil
# for a creature still in the party, and Float::INFINITY for an on-field battler without an
# action. The AI evaluates the moves of its party members when it considers switching
# (switch_actions_generate_for -> move_action_for -> move_power -> real_base_power), so as soon
# as a benched creature knows Fusion Flare while another launcher has a Fusion Bolt in
# turn_actions (or the reverse), the battle crashes with NoMethodError (undefined method `>' for
# nil). Kyurem/Reshiram/Zekrom-only in practice in the official games, but the Randomizer hands
# these moves out to anyone.
#
# Same logic as PSDK, with the order comparison going through Logic#battler_attacks_after?,
# which already returns false unless both attack orders are Integers. No boost is predicted in
# that case, which is right: a benched creature cannot chain a Fusion move this turn.
module Battle
  class Move
    class FusionFlare
      module AttackOrderGuard
        # @param user [PFM::PokemonBattler] user of the move
        # @param target [PFM::PokemonBattler] target of the move
        # @return [Boolean]
        def boosted_move?(user, target)
          other_move_actions = logic.actions_of_type(Actions::Attack, logic.turn_actions).select do |a|
            Actions::Attack.from(a).launcher != user && Actions::Attack.from(a).move.db_symbol == fusion_move
          end
          return false if other_move_actions.empty?

          return other_move_actions.any? do |move_action|
            other = Actions::Attack.from(move_action).launcher
            next false unless logic.battler_attacks_after?(user, other) && other.last_successful_move_is?(fusion_move)

            next user.attack_order == other.attack_order.next
          end
        end
      end
      prepend AttackOrderGuard
    end
  end
end
