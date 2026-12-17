module PFM
  # Commandes de confort appelées depuis la console de debug ou un event.
  class Pokedex
    # Marque vu et capturé tout le dex courant.
    def complete_current_pokedex
      dex = data_dex(variant)
      return log_error("Dex introuvable pour le variant #{variant}.") unless dex

      dex.creatures.each do |creature|
        mark_seen(creature.db_symbol)
        mark_captured(creature.db_symbol)
      end

      calibrate
    end
  end
end
