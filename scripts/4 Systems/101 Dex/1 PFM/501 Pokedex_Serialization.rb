# Opérations pures sur le payload JSON du Pokédex Global.
module PokedexPayload
  module_function

  # Clés portant une liste de db_symbols : fusion par union.
  SET_KEYS = %w[captured non_dex_captured].freeze
  # Clés portant un masque de formes par espèce : fusion par OU binaire.
  MASK_KEYS = %w[
    seen caught_forms shiny_caught_forms
    non_dex_caught_forms non_dex_seen_forms non_dex_shiny_caught_forms
  ].freeze
  # Clés portant un compteur par espèce : fusion par maximum.
  COUNTER_KEYS = %w[fought captured_count].freeze

  # Fusionne deux payloads sans jamais perdre d'entrée.
  # @param existing [Hash] payload déjà présent dans GlobalPokedex.dat
  # @param incoming [Hash] payload exporté depuis la partie courante
  # @return [Hash]
  def merge(existing, incoming)
    # Les clés hors des trois familles connues sont reportées telles quelles :
    # une version antérieure du jeu ne doit pas détruire ce qu'une version
    # ultérieure a ajouté. L'entrant l'emporte, faute de règle de fusion.
    merged = existing.merge(incoming)

    SET_KEYS.each do |key|
      merged[key] = (existing[key].to_a | incoming[key].to_a)
    end

    MASK_KEYS.each do |key|
      merged[key] = combine(existing[key], incoming[key]) { |left, right| left | right }
    end

    COUNTER_KEYS.each do |key|
      merged[key] = combine(existing[key], incoming[key]) { |left, right| left > right ? left : right }
    end

    return merged
  end

  # Fusionne deux tables espèce vers entier avec l'opération fournie.
  # @param existing [Hash, nil]
  # @param incoming [Hash, nil]
  # @yield [left, right] valeur existante et valeur entrante pour une espèce présente des deux côtés
  # @yieldreturn [Integer] valeur fusionnée retenue pour cette espèce
  # @return [Hash]
  def combine(existing, incoming)
    result = (existing || {}).transform_values(&:to_i)

    (incoming || {}).each do |species, value|
      current = result[species]
      result[species] = current ? yield(current, value.to_i) : value.to_i
    end

    return result
  end

  # Clé de liste du dex principal soumise au périmètre du dex courant, et son pendant hors dex.
  SCOPED_SET_KEY = 'captured'
  SCOPED_SET_DESTINATION = 'non_dex_captured'
  # Clés de masques de formes du dex principal, et leur pendant hors dex.
  SCOPED_MASK_DESTINATIONS = {
    'seen' => 'non_dex_seen_forms',
    'caught_forms' => 'non_dex_caught_forms',
    'shiny_caught_forms' => 'non_dex_shiny_caught_forms'
  }.freeze

  # Répartit les espèces du payload de part et d'autre du périmètre du dex courant.
  # @param payload [Hash]
  # @param allowed [Array<String>] db_symbols autorisés
  # @return [Hash] si allowed est vide, le payload d'origine (même objet) ; sinon
  #   un nouveau payload qui ne partage aucun objet mutable avec l'original.
  def partition_by_scope(payload, allowed)
    # Les clés du payload viennent de JSON.parse : sans cette normalisation, une
    # liste de Symbol ne matcherait rien et tout le dex principal partirait hors dex.
    allowed = allowed.map(&:to_s)
    return payload if allowed.empty?

    result = Marshal.load(Marshal.dump(payload))

    partition_captured(result, allowed)
    SCOPED_MASK_DESTINATIONS.each { |scoped, out_of_scope| partition_masks(result, allowed, scoped, out_of_scope) }

    return result
  end

  # Répartit la liste des espèces capturées de part et d'autre du périmètre.
  # @param result [Hash] payload mutable
  # @param allowed [Array<String>]
  def partition_captured(result, allowed)
    every_species = result[SCOPED_SET_KEY].to_a | result[SCOPED_SET_DESTINATION].to_a

    result[SCOPED_SET_KEY] = every_species & allowed
    result[SCOPED_SET_DESTINATION] = every_species - allowed
  end

  # Répartit une table de masques de formes de part et d'autre du périmètre.
  # @param result [Hash] payload mutable
  # @param allowed [Array<String>]
  # @param scoped_key [String]
  # @param out_of_scope_key [String]
  def partition_masks(result, allowed, scoped_key, out_of_scope_key)
    every_mask = combine(result[scoped_key], result[out_of_scope_key]) { |left, right| left | right }

    in_scope, out_of_scope = every_mask.partition { |species, _| allowed.include?(species) }

    result[scoped_key] = in_scope.to_h
    result[out_of_scope_key] = out_of_scope.to_h
  end
end

module PFM
  # Sérialisation du Pokédex vers et depuis le payload JSON du Pokédex Global.
  class Pokedex
    # Exporte l'état courant du Pokédex.
    # @return [String] payload JSON
    def export_to_json
      return export_payload.to_json
    end

    # Remplace l'état courant par celui du payload fourni.
    # @param json_data [String] payload JSON
    def import_from_json(json_data)
      import_payload(JSON.parse(json_data))
    end

    # Couture entre les couches de stockage : chacune complète le payload plutôt
    # que de reparser le JSON produit par la précédente.
    # @return [Hash]
    def export_payload
      return {
        'seen' => @has_seen_and_forms.transform_keys(&:to_s),
        'captured' => @has_captured.map(&:to_s),
        'caught_forms' => @has_caught_and_forms.transform_keys(&:to_s),
        'fought' => @nb_fought.transform_keys(&:to_s),
        'captured_count' => @nb_captured.transform_keys(&:to_s)
      }
    end

    # @param data [Hash] payload déjà décodé
    def import_payload(data)
      clear_entries

      data['seen']&.each { |species, value| @has_seen_and_forms[species.to_sym] = value.to_i }
      data['captured']&.each { |species| @has_captured << species.to_sym }
      data['caught_forms']&.each { |species, value| @has_caught_and_forms[species.to_sym] = value.to_i }
      data['fought']&.each { |species, value| @nb_fought[species.to_sym] = value.to_i }
      data['captured_count']&.each { |species, value| @nb_captured[species.to_sym] = value.to_i }

      calibrate
    end

    # Vide toutes les entrées puis recalibre les compteurs.
    def wipe_all_entries
      clear_entries
      calibrate
    end

    # Vide les structures d'entrées sans recalibrer.
    def clear_entries
      @has_seen_and_forms.clear
      @has_captured.clear
      @has_caught_and_forms.clear
      @nb_fought.clear
      @nb_captured.clear
    end
  end
end
