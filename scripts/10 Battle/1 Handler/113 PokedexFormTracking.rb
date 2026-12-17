module PFM
  class PokemonBattler
    # Enregistre au Pokédex la forme réellement montrée au joueur, au moment où
    # elle l'est. Le moteur n'enregistrait qu'en fin de combat, ce qui perdait
    # toute forme temporaire déjà retombée, le mode Zen au premier chef.
    module PokedexFormTracking
      # Change the form of the Pokemon
      # @param reason [Symbol] what called form_calibrate
      def form_calibrate(reason = :menu)
        result = super
        mark_battle_form_seen

        return result
      end

      # Setup the Illusion of the Pokémon
      # @param pokemon [PFM::Pokemon, nil] créature imitée, nil pour lever l'illusion
      def illusion=(pokemon)
        super
        # Après `super` l'objet porte l'apparence à enregistrer : celle qu'il
        # imite quand l'illusion se pose, la sienne quand elle tombe.
        mark_battle_form_seen
      end

      private

      def mark_battle_form_seen
        return unless $pokedex

        $pokedex.mark_seen(id, form, forced: true)
      end
    end

    prepend PokedexFormTracking
  end
end

module Battle
  class Logic
    class SwitchHandler
      # Enregistre la forme d'une créature dès son arrivée sur le terrain, sans
      # attendre la fin du combat qu'elle peut ne pas voir.
      module PokedexEntryTracking
        # Perform the switch between two Pokemon
        # @param who [PFM::PokemonBattler] Pokemon who is switched out
        # @param with [PFM::PokemonBattler, nil] Pokemon who is switched in
        def execute_switch_events(who, with)
          result = super
          $pokedex&.mark_seen(with.id, with.form, forced: true) if with

          return result
        end
      end

      prepend PokedexEntryTracking
    end
  end
end
