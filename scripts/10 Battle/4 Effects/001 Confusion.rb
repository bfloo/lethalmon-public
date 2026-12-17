module Battle
  module Effects
    # Effect describing confusion
    class Confusion < PokemonTiedEffectBase
      # Function called when we try to use a move as the user (returns :prevent if user fails)
      # @param user [PFM::PokemonBattler]
      # @param targets [Array<PFM::PokemonBattler>]
      # @param move [Battle::Move]
      # @return [:prevent, nil] :prevent if the move cannot continue
      def on_move_prevention_user(user, targets, move)
        return if dead? || user != @pokemon
        return if user.asleep? || user.frozen?

        if @counter == 1 # Last turn
          move.scene.display_message_and_wait(parse_text_with_pokemon(19, 351, user))
          kill
        else
          move.scene.visual.show_status_animation(user, :confusion)
          move.scene.display_message_and_wait(parse_text_with_pokemon(19, 348, user))
          if bchance?(damage_chance)
            move.logic.damage_handler.damage_change(confuse_damage, user) do
              move.scene.display_message_and_wait(parse_text(18, 83))
            end
            return :prevent
          end
        end
      end
    end
  end
end
