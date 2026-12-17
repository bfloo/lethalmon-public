module PFM
  # Greffe le chargement du Pokédex Global sur l'expansion des variables globales.
  class GameState
    # Réenregistre le hook du moteur sous la même clé.
    on_expand_global_variables(:pokedex) do
      $pokedex = @pokedex
      @pokedex.game_state = self
      @pokedex.set_form_caught

      begin
        PokedexGlobal.load_pokedex_info
      rescue StandardError => e
        log_error("Échec du chargement du Pokédex Global : #{e.message}")
      end
    end
  end
end

module GamePlay
  # Écrit le Pokédex Global avant chaque sauvegarde de partie.
  class Save
    # Écrit le Pokédex Global avant chaque sauvegarde de partie.
    module SavePokedexGlobal
      # Save a game
      # @param filename [String, nil] name of the save file (nil = auto name the save file)
      # @param no_file [Boolean] tell if the save should not be saved to file and just be returned
      def save(filename = nil, no_file = false)
        unless no_file
          begin
            # Garde volontairement redondante avec celle de update_pokedex_info : ne pas la « nettoyer ».
            PokedexGlobal.update_pokedex_info unless PokedexGlobal.local_pokedex?
          rescue StandardError => e
            log_error("Échec de la mise à jour du Pokédex Global : #{e.message}")
          end
        end

        super
      end
    end

    class << self
      prepend SavePokedexGlobal
    end
  end
end
