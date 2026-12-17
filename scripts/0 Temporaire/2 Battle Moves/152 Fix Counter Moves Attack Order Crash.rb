# Counter, Mirror Coat and Metal Burst must not crash when a foe has no attack order.
#
# Battle::Move::Mechanics::Counter#last_attacker sorts the foes with
# `b.attack_order <=> a.attack_order`. attack_order is set once per turn (Float::INFINITY for every
# battler on the field, then an Integer for those attacking), so a creature sent in during the turn
# that had never been on the field yet keeps attack_order = nil. In a double battle, as soon as a
# foe is replaced mid-turn (U-turn, Volt Switch, Flip Turn, Eject Button, Emergency Exit...) by such
# a creature, the comparison returns nil and sort raises ArgumentError (comparison of
# PFM::PokemonBattler with PFM::PokemonBattler failed). These moves have a negative priority, so
# they nearly always run after that replacement.
#
# A battler without attack order did not attack this turn: it is sorted last. The order between
# the other foes is unchanged.
module Battle
  class Move
    module Mechanics
      module Counter
        private

        # Get the last pokemon that used a skill over the user
        # @param user [PFM::PokemonBattler]
        # @return [PFM::PokemonBattler, nil]
        def last_attacker(user)
          # @type [Array<PFM::PokemonBattler>]
          foes = logic.foes_of(user).sort_by { |foe| -(foe.attack_order || -1) } # higher = first
          attacker = foes.find { |foe| foe.move_history&.last&.targets&.include?(user) && foe.move_history.last.turn == $game_temp.battle_turn }
          return attacker
        end
        alias counter_last_attacker last_attacker
      end
    end
  end
end
