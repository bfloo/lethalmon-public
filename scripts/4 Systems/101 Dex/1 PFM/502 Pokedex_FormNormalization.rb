# Définition unique de « forme transitoire » dans le projet, appliquée à la
# frontière du Pokédex (`PFM::Pokedex::TransientFormGuard`) comme à la
# normalisation des masques déjà présents dans le Pokédex Global.
module PokedexFormNormalization
  module_function

  # Forme sous laquelle une créature doit être enregistrée : la forme elle-même
  # si les données la décrivent comme légitime, sa forme de départ si elle est
  # transitoire. Contrairement à `normalize_mask`, qui peut retirer un bit dont
  # la cible a disparu des données, on rend ici la forme d'origine plutôt que
  # rien : refuser d'enregistrer serait pire que d'enregistrer une forme exacte.
  # @param db_symbol [Symbol, String]
  # @param form [Integer]
  # @return [Integer]
  def base_form_for(db_symbol, form)
    creature = data_creature(db_symbol.to_sym)
    return form if undescribed_creature?(creature)

    target = transient_form_replacements(creature).fetch(form, form)
    return form_numbers(creature).include?(target) ? target : form
  end

  # Clés portant un masque de formes par espèce, dex principal et hors dex.
  MASK_KEYS = %w[
    seen caught_forms shiny_caught_forms
    non_dex_seen_forms non_dex_caught_forms non_dex_shiny_caught_forms
  ].freeze
  # Clés portant une liste de db_symbols.
  SET_KEYS = %w[captured non_dex_captured].freeze
  # Clés portant un compteur par espèce.
  COUNTER_KEYS = %w[fought captured_count].freeze
  # Forme sous laquelle une forme transitoire est réenregistrée.
  BASE_FORM = 0
  # Espèces dont la Primal porte le numéro de forme rendu par `primal_form`.
  PRIMAL_SPECIES = %i[groudon kyogre].freeze
  # Numéro de forme rendu par `primal_form` lors d'une Primal-Réversion.
  PRIMAL_FORM = 1
  # Méga atteintes par une capacité et non par une gemme, donc invisibles aux
  # évolutions des données : numéro de forme par espèce.
  SKILL_MEGA_FORMS = { rayquaza: 30 }.freeze

  # Normalise tous les masques de formes d'un payload.
  # @param payload [Hash]
  # @return [Hash] un nouveau payload ; les masques d'origine ne sont pas mutés
  def normalize(payload)
    result = payload.dup

    MASK_KEYS.each do |key|
      masks = result[key]
      next unless masks.is_a?(Hash)

      result[key] = normalize_masks(masks)
    end

    return drop_vanished_species(payload, result)
  end

  # Retire des listes et des compteurs les espèces qui ne subsistent dans aucun
  # masque de formes *non nul* après normalisation. Une espèce ne sort des
  # masques que si toutes ses formes enregistrées sont absentes des données ;
  # la laisser capturée sans être vue donnerait une entrée que `calibrate`
  # compterait de travers. Voir `masked_species` pour la raison de la garde
  # sur les valeurs des masques, pas seulement leurs clés.
  # @param payload [Hash] payload d'origine
  # @param result [Hash] payload dont les masques sont déjà normalisés
  # @return [Hash] result, complété
  def drop_vanished_species(payload, result)
    vanished = masked_species(payload) - masked_species(result)
    return result if vanished.empty?

    SET_KEYS.each do |key|
      species_list = result[key]
      result[key] = species_list - vanished if species_list.is_a?(Array)
    end

    COUNTER_KEYS.each do |key|
      counters = result[key]
      result[key] = counters.reject { |species, _| vanished.include?(species) } if counters.is_a?(Hash)
    end

    return result
  end

  # Espèces portées par au moins un masque de formes *réellement* non nul du
  # payload. Une clé dont le masque vaut déjà zéro (ex. `unmark_seen` qui vide
  # un masque sans retirer sa clé, ou un `null` JSON converti en 0 par
  # `PokedexPayload.combine`) ne compte pour rien : elle ne doit ni sauver
  # l'espèce du retrait, ni la faire passer pour disparue si elle l'était déjà
  # avant normalisation.
  # @param payload [Hash]
  # @return [Array<String>]
  def masked_species(payload)
    return MASK_KEYS.flat_map do |key|
      payload[key].is_a?(Hash) ? payload[key].select { |_, mask| mask.to_i.positive? }.keys : []
    end.uniq
  end

  # Normalise une table espèce vers masque, en retirant les espèces devenues vides.
  # @param masks [Hash]
  # @return [Hash]
  def normalize_masks(masks)
    normalized = {}

    masks.each do |db_symbol, mask|
      value = normalize_mask(db_symbol, mask.to_i)
      normalized[db_symbol] = value unless value.zero?
    end

    return normalized
  end

  # Normalise le masque d'une espèce.
  # @param db_symbol [String, Symbol]
  # @param mask [Integer]
  # @return [Integer]
  def normalize_mask(db_symbol, mask)
    creature = data_creature(db_symbol.to_sym)
    return mask if undescribed_creature?(creature)

    known_forms = form_numbers(creature)
    replacements = transient_form_replacements(creature)

    return set_form_numbers(mask).reduce(0) do |result, form|
      target = replacements.fetch(form, form)
      known_forms.include?(target) ? result | (1 << target) : result
    end
  end

  # Vraie quand les données ne décrivent pas l'espèce demandée : soit elles ne
  # sont pas chargées, soit le moteur a rendu son entité de repli `:__undef__`.
  # Les formes de ce repli sont celles d'une autre espèce et ne disent donc rien
  # de celle qu'on normalise. La garde porte sur l'identité, comme le moteur le
  # fait lui-même dans `PFM::Pokedex`.
  # @param creature [Studio::Creature, nil]
  # @return [Boolean]
  def undescribed_creature?(creature)
    return true if creature.nil?

    return creature.db_symbol.to_sym == :__undef__
  end

  # Formes transitoires d'une espèce, associées à la forme qui les remplace.
  # @param creature [Studio::Creature]
  # @return [Hash{Integer => Integer}]
  def transient_form_replacements(creature)
    db_symbol = creature.db_symbol.to_sym
    replacements = mega_form_replacements(creature)

    skill_mega_form = SKILL_MEGA_FORMS[db_symbol]
    replacements[skill_mega_form] = BASE_FORM if skill_mega_form
    replacements[PRIMAL_FORM] = BASE_FORM if PRIMAL_SPECIES.include?(db_symbol)

    # Filet de sécurité : il ne couvre que les formes laissées de côté par les
    # règles exactes ci-dessus, sous peine de les écraser toutes et de ramener
    # en forme 0 une Méga partant d'une forme non nulle.
    form_numbers(creature).each do |form|
      next if replacements.key?(form)

      replacements[form] = BASE_FORM if form >= high_form_threshold
    end

    return replacements
  end

  # Seuil à partir duquel une forme déclarée dans les données est transitoire
  # par construction, complément des trois règles ci-dessus.
  # @return [Integer]
  def high_form_threshold
    return GamePlay::Dex::Presenter::MAX_SELECTABLE_FORM + 1
  end

  # Méga-Évolutions déclarées par les données, associées à leur forme de départ.
  # @param creature [Studio::Creature]
  # @return [Hash{Integer => Integer}]
  def mega_form_replacements(creature)
    replacements = {}

    creature.forms.each do |form|
      Array(form.evolutions).each do |evolution|
        next unless evolution.condition_data(:gemme)

        replacements[evolution.form] = form.form
      end
    end

    return replacements
  end

  # Numéros de forme déclarés par les données pour une espèce.
  # @param creature [Studio::Creature]
  # @return [Array<Integer>]
  def form_numbers(creature)
    return creature.forms.map(&:form)
  end

  # Numéros de forme portés par un masque.
  # @param mask [Integer]
  # @return [Array<Integer>]
  def set_form_numbers(mask)
    return [] if mask <= 0

    return (0...mask.bit_length).select { |form| mask[form] == 1 }
  end
end
