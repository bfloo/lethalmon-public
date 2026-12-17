module PFM
  class Storage
    # Trie une boîte par rang de Dex, en compactant les emplacements vides à la fin
    # @param index [Integer] index de la boîte à trier
    # @param variant [Symbol] :national ou :regional
    def sort_box_by_dex(index, variant)
      content = get_box_content(index) # Array<PFM::Pokemon,nil> vivant
      target_dex = data_dex(variant)
      national_dex = variant == :national ? target_dex : data_dex(:national)

      entries = content.each_with_index.reject { |pokemon, _| pokemon.nil? }
      entries.sort_by! { |pokemon, original_index| dex_sort_key(pokemon, target_dex, national_dex, original_index) }

      sorted_pokemon = entries.map { |pokemon, _| pokemon }
      content.replace(sorted_pokemon + Array.new(content.size - sorted_pokemon.size))
    end

    # Trie l'intégralité du stockage par rang de Dex, en redistribuant les Pokémon
    # dans les boîtes de façon compacte (les boîtes excédentaires sont vidées)
    # @param variant [Symbol] :national ou :regional
    def sort_all_boxes_by_dex(variant)
      target_dex = data_dex(variant)
      national_dex = variant == :national ? target_dex : data_dex(:national)

      pokemons = []
      each_pokemon { |pokemon| pokemons << pokemon }
      pokemons = pokemons.each_with_index
                          .sort_by { |pokemon, original_index| dex_sort_key(pokemon, target_dex, national_dex, original_index) }
                          .map { |pokemon, _| pokemon }

      slices = pokemons.each_slice(BOX_SIZE).to_a
      boxes.each_with_index do |box, index|
        box.content.replace(Array.new(BOX_SIZE) { |i| slices[index]&.[](i) })
      end
    end

    private

    # Clé de tri à paliers [groupe, rang, index_original]
    # groupe 0 = présent dans le dex cible (classé par ce dex)
    # groupe 1 = absent du dex cible, présent dans le dex national (repli)
    # groupe 2 = absent des deux (cas extrême, ordre d'origine conservé)
    # @param pokemon [PFM::Pokemon]
    # @param target_dex [Studio::Dex]
    # @param national_dex [Studio::Dex]
    # @param original_index [Integer]
    # @return [Array(Integer, Integer, Integer)]
    def dex_sort_key(pokemon, target_dex, national_dex, original_index)
      rank = dex_creature_rank(pokemon, target_dex)
      return [0, rank, original_index] if rank

      rank = dex_creature_rank(pokemon, national_dex)
      return [1, rank, original_index] if rank

      return [2, 0, original_index]
    end

    # @param pokemon [PFM::Pokemon]
    # @param dex_data [Studio::Dex]
    # @return [Integer, nil] nil si absent (volontairement différent du 0 utilisé
    #   ailleurs comme sentinelle "non trouvé", car 0 collisionnerait avec un
    #   vrai rang 0/1 et casserait la séparation des paliers)
    def dex_creature_rank(pokemon, dex_data)
      i = dex_data.creatures.find_index { |creature| creature.db_symbol == pokemon.db_symbol }
      return i ? i + dex_data.start_id : nil
    end
  end
end
