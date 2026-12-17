# Abandon de combat de dresseur : le bouton Fuite propose d'abandonner, ce qui
# déclenche la séquence de défaite standard (texte, perte d'argent, retour PC).
# Textes : Data/Text/Dialogs/311122.csv (0 = prompt, 1 = Oui, 2 = Non).
=begin
module Battle
  class Logic
    attr_accessor :forfeit_battle
  end
end

module Battle
  class Logic
    class BattleEndHandler
      module ForfeitBlackOut
        def handle_black_out_events(players_creatures)
          return super unless logic.forfeit_battle

          # Pokémon pas tous KO : on reproduit la branche défaite de l'original.
          return if $game_temp.battle_can_lose || logic.battle_result != 2

          $game_player.leave_cycling_state
          $game_player.z = 0
          handle_return_to_home_or_center
        end
      end

      prepend ForfeitBlackOut
    end
  end
end

module BattleUI
  class PlayerChoice
    module ForfeitChoice
      def choice_flee
        return super unless scene.logic.battle_info.trainer_battle?

        # start_index = 1 : curseur sur "Non" par défaut.
        choice = scene.display_message_and_wait(
          text_get(311_122, 0),
          2,
          text_get(311_122, 1),
          text_get(311_122, 2)
        )
        return false unless choice == 0

        scene.logic.forfeit_battle = true
        scene.logic.battle_result = 2
        @result = :flee
        return true
      end

      # En trainer battle l'intention est déjà gérée par le prompt : pas de
      # message "Impossible de fuir", juste le buzzer.
      def show_flee_choice_failure(play_buzzer: true, show_hide: true)
        return super unless scene.logic.battle_info.trainer_battle?

        play_buzzer_se if play_buzzer
      end
    end

    prepend ForfeitChoice
  end
end

module Battle
  class Scene
    module ForfeitFleeAttempt
      def flee_attempt
        return super unless @logic.forfeit_battle

        # Pas de super : il passerait par FleeHandler qui bloque la fuite en
        # trainer battle. wait_input = true pour que la défaite attende l'input.
        @message_window.width = @visual.viewport.rect.width if @visual.viewport
        @message_window.wait_input = true
        @next_update = :battle_end
      end
    end

    prepend ForfeitFleeAttempt
  end
end
=end