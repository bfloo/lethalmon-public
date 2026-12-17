module PFM
  class Daycare
    # Yield a block on each Pokemon of the daycares
    # @yieldparam pokemon [PFM::Pokemon]
    def each_pokemon
      @daycares&.each do |daycare|
        daycare[:pokemon]&.each { |pokemon| yield(pokemon) if pokemon }
      end
    end
  end

  class GameState
    # Rattrape à chaque ouverture de partie les formes shiny des créatures
    # possédées : les sauvegardes en cours n'en ont jamais tracé, et une créature
    # obtenue par échange, cadeau ou éclosion n'emprunte pas le chemin de capture.
    #
    # Clé propre au projet, donc enregistrée après celles du moteur : le hook
    # tourne une fois le Pokédex Global importé et les boîtes converties.
    on_expand_global_variables(:pokedex_shiny_backfill) do
      @pokedex&.backfill_shiny(shiny_backfill_creatures)
    rescue StandardError => e
      log_error("Échec du rattrapage des formes shiny : #{e.message}")
    end

    private

    # Créatures que le joueur possède, tous rangements confondus.
    # @return [Array<PFM::Pokemon>]
    def shiny_backfill_creatures
      creatures = @actors.to_a.compact
      @storage&.each_pokemon { |pokemon| creatures << pokemon }
      @storage&.battle_boxes&.each { |box| creatures.concat(box.content.to_a.compact) }
      @daycare&.each_pokemon { |pokemon| creatures << pokemon }

      return creatures
    end
  end
end
