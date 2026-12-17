module Battle
  module Effects
    # Empêche temporairement un Pokémon d'agir (similaire à Flinch mais persiste plusieurs tours)
    class SkipTurn < PokemonTiedEffectBase
      # Création du nouvel effet
      # @param logic [Battle::Logic]
      # @param target [PFM::PokemonBattler]
      # @param duration [Integer] nombre de tours avant suppression
      def initialize(logic, target, duration = 3)
        super(logic, target)
        self.counter = duration
      end

      # @param handler [Battle::Logic::SwitchHandler]
      # @param pokemon [PFM::PokemonBattler]
      # @param skill [Battle::Move, nil]
      # @param reason [Symbol]
      # @return [:prevent, nil]
      def on_switch_prevention(handler, pokemon, skill, reason)
        puts "switch revention?"
        return if pokemon != @pokemon
        return handler.prevent_change do
          handler.scene.display_message_and_wait(parse_text_with_pokemon(19, 1258, @pokemon))
        end
      end

      # Appelé à chaque tentative d'action (avant que le move parte)
      # @return [:prevent, nil]
      def on_move_prevention_user(user, targets, move)
        puts "here ?"
        return if user != @pokemon
        move.scene.display_message_and_wait(parse_text_with_pokemon(19, 1259, user))
        return :prevent
      end

      # Nom de l'effet
      def name
        :skip_turn
      end
    end
  end
end
