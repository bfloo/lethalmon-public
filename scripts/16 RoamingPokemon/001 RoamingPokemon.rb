module RoamingPokemon
  module_function

  # Initialise l'état roaming pour une nouvelle save.
  # Roll shiny par entrée (1/SHINY_DENOMINATOR) et flags par défaut.
  def init_roaming_pokemon
    $lethalmon_state[:roaming_pokemon] = META[:ROAMING_POKEMON].map do |meta|
      next build_entry_state(meta)
    end
  end

  # Merge les changements de META dans la save existante.
  # Préserve caught / shiny des entrées connues, ajoute les nouvelles.
  #
  # @note Reconstruit $lethalmon_state[:roaming_pokemon] avec de NOUVEAUX
  #   objets Hash à chaque Scene_Map.new. Le reste du module ne garde donc
  #   jamais de ref d'entrée entre frames : résolution live par clé via
  #   entry_for, event_id dans @event_id_by_key. Cf. README.md.
  def synchronize
    current_state = $lethalmon_state[:roaming_pokemon]
    current_by_key = current_state.each_with_object({}) { |entry, hash| hash[entry[:key]] = entry }

    $lethalmon_state[:roaming_pokemon] = META[:ROAMING_POKEMON].map do |meta|
      existing = current_by_key[meta[:key]]
      next build_entry_state(meta, caught: existing[:caught], shiny: existing[:shiny]) if existing

      next build_entry_state(meta)
    end
  end

  # Construit l'état runtime d'une entrée roaming.
  #
  # @param meta [Hash] entrée META
  # @param caught [Boolean]
  # @param shiny [Boolean, nil] forcé si non-nil, sinon rollé
  # @return [Hash]
  def build_entry_state(meta, caught: false, shiny: nil)
    shiny = rand(SHINY_DENOMINATOR) == 0 if shiny.nil?
    return meta.dup.merge(
      caught: caught,
      fled: false,
      shiny: shiny,
      cried: false
    )
  end

  # Résout le Hash live d'une entrée à partir de sa clé.
  # Lit toujours le tableau courant pour éviter les refs périmées post-synchronize.
  #
  # @param key [Symbol]
  # @return [Hash, nil]
  def entry_for(key)
    return $lethalmon_state[:roaming_pokemon].find { |entry| entry[:key] == key }
  end

  # Retourne l'event RMXP lié à une entrée via la map transitoire
  # @event_id_by_key (l'event_id n'est jamais stocké dans le Hash reconstruit).
  #
  # @param data [Hash]
  # @return [Game_Event, nil]
  def event_for(data)
    event_id = (@event_id_by_key || {})[data[:key]]
    return nil unless event_id

    return $game_map.events[event_id]
  end

  # Fige l'event sur sa case (snap à la grille) et arrête son animation de
  # marche. À appeler avant un trigger combat ou un erase, pour éviter qu'un
  # event en plein mouvement contamine le snapshot pris par Battle::Visual
  # ou laisse un Sprite_Character à des coords écran incohérentes après
  # erase (event.erase met @x/@y = -10 mais ignore @real_x/@real_y, dont la
  # valeur d'interpolation survit au combat et peut leaker côté Spriteset_Map
  # à la re-création post-combat).
  #
  # @param event [Game_Event, nil]
  # @return [void]
  def freeze_event_position(event)
    return unless event

    event.moveto(event.x, event.y)
    event.straighten
  end

  # Entrées non-caught de la map courante avec event matché.
  # Clés mises en cache au chargement de la map ; entrées résolues live.
  #
  # @return [Array<Hash>]
  def current_map_entries
    keys = @current_map_keys || []
    return keys.each_with_object([]) do |key, entries|
      entry = entry_for(key)
      next if entry.nil? || entry[:caught]

      entries << entry
    end
  end

  # Scanne la page active de chaque event de la map à la recherche d'un
  # Script Call `interact_roaming_pokemon(:key)`. Seule la page active est
  # scannée (game_event.list = commandes de la page dont les conditions sont
  # remplies), pour qu'un event multi-pages mappant plusieurs keys à un même
  # sprite n'expose qu'une seule key à la fois. Cf. README.md.
  #
  # @return [Hash{Symbol => Integer}] key => event_id
  def scan_map_roaming_events
    result = {}
    $game_map.events.each do |event_id, game_event|
      commands = game_event.list
      next unless commands

      commands.each do |command|
        next unless [355, 655].include?(command.code)

        match = command.parameters[0]&.match(/interact_roaming_pokemon\(:(\w+)\)/)
        next unless match

        result[match[1].to_sym] = event_id
        break
      end
    end

    return result
  end

  # Résout les event_ids de la map courante et cache les clés actives.
  # Appelé une fois par chargement de map depuis auto_setup_if_needed.
  def resolve_current_map_entries
    @event_id_by_key = scan_map_roaming_events
    @current_map_keys = @event_id_by_key.keys
  end

  # Valeur d'un tableau indexée par le badge count (clampée).
  #
  # @param array [Array]
  # @return [Object]
  def badge_index(array)
    badge = $game_variables[Yuki::Var::Badge_Count]
    return array[[badge, array.length - 1].min]
  end

  # Hash de Pokémon de l'entrée pour le badge count courant. Sert au sprite,
  # au cri et au combat, qui suivent donc tous l'espèce du Randomizer.
  #
  # @param data [Hash]
  # @return [Hash]
  def current_pokemon_hash(data)
    return randomized_pokemon_hash(badge_index(data[:pokemon]))
  end

  # Hash avec l'espèce du Randomizer (module Pokémon sauvages). Le tirage est
  # fait une fois par espèce d'origine puis mémorisé dans la save : en Full
  # random aussi, le sprite, le cri et le combat concordent. Les attaques et le
  # talent d'origine sont retirés (pensés pour l'autre espèce).
  #
  # @param hash [Hash]
  # @return [Hash]
  def randomized_pokemon_hash(hash)
    randomizer = PFM.game_state.randomizer
    return hash unless randomizer.wild_pokemon.enabled?

    memo = ($lethalmon_state[:roaming_randomizer] ||= {})
    species, form = memo[[hash[:id], hash[:form]]] ||= randomizer.wild_species_for(hash[:id], hash[:form])
    return hash.except(*RANDOMIZER_DROPPED_KEYS).merge(id: species, form: form)
  end

  # Construit le PFM::Pokemon de l'entrée via generate_from_hash.
  # Injecte le shiny persisté pour matcher le sprite OW.
  # Applique les bonus par défaut du comportement : IV parfaites (aggressive)
  # et talent caché (fleeing). Une clé stats: / ability: explicite dans le
  # hash de l'entrée désactive le défaut correspondant.
  #
  # @param data [Hash]
  # @return [PFM::Pokemon]
  def build_pokemon(data)
    hash = current_pokemon_hash(data).dup
    hash[:shiny] = data[:shiny]
    apply_aggressive_perfect_ivs(hash) if data[:behavior] == BEHAVIOR_AGGRESSIVE
    pokemon = PFM::Pokemon.generate_from_hash(hash)
    apply_hidden_ability(pokemon) if data[:behavior] == BEHAVIOR_FLEEING && !hash.key?(:ability)
    # Déjà tiré (randomized_pokemon_hash) : le combat ne doit pas le remplacer à nouveau
    pokemon.keep_species_from_randomizer if PFM.game_state.randomizer.wild_pokemon.enabled?
    return pokemon
  end

  # Injecte AGGRESSIVE_PERFECT_IV_COUNT IV parfaites sur des stats distinctes
  # tirées au hasard, via la clé stats: consommée par iv_data_initialize.
  # Injection avant generate_from_hash pour que les PV courants soient
  # calculés sur les bonnes IV (les setters iv_* post-création laisseraient
  # @hp calé sur l'ancien max). Les slots nil retombent sur le tirage
  # aléatoire normal.
  #
  # @param hash [Hash] hash de génération (muté)
  # @return [void]
  def apply_aggressive_perfect_ivs(hash)
    return if hash.key?(:stats)

    stats_config = Configs.stats
    indexes = [stats_config.hp_index, stats_config.atk_index, stats_config.dfe_index,
               stats_config.spd_index, stats_config.ats_index, stats_config.dfs_index]
    stats = Array.new(indexes.max + 1)
    indexes.sample(AGGRESSIVE_PERFECT_IV_COUNT).each { |index| stats[index] = PERFECT_IV_VALUE }
    hash[:stats] = stats
  end

  # Force le talent caché (index HIDDEN_ABILITY_INDEX de la CreatureForm).
  # Set ability ET ability_index post-création : passer ability: dans le hash
  # de génération ne set pas @ability_index (cf. ability_initialize), ce qui
  # fausserait évolutions et changements de forme.
  #
  # @param pokemon [PFM::Pokemon]
  # @return [void]
  def apply_hidden_ability(pokemon)
    hidden_ability = pokemon.data.abilities[HIDDEN_ABILITY_INDEX]
    return unless hidden_ability

    pokemon.ability_index = HIDDEN_ABILITY_INDEX
    pokemon.ability = data_ability(hidden_ability).id
  end

  # Cherche une entrée engageable par clé. Nil si caught ou fled.
  #
  # @param key [Symbol]
  # @return [Hash, nil]
  def find_interactable_entry(key)
    entry = entry_for(key)
    return nil unless entry
    return nil if entry[:caught] || entry[:fled]

    return entry
  end

  # Retourne la 1re entrée avec needs_battle encore résolvable, puis clear
  # le flag sur TOUTES les entrées. Clear global pour éviter qu'un flag posé
  # sur une entrée co-localisée force un combat à la frame suivante après
  # que le joueur s'est déplacé. Le flag est recalculé chaque frame par
  # update_single.
  #
  # @param entries [Array<Hash>]
  # @return [Hash, nil]
  def find_pending_battle(entries)
    entry = entries.find { |entry| entry[:needs_battle] && !entry[:caught] && !entry[:fled] }
    entries.each { |entry| entry[:needs_battle] = false }
    return entry
  end

  # Lance le combat et stocke la clé (+ le Pokémon exact construit) pour
  # la résolution post-combat. Jamais le Hash, pour survivre à synchronize.
  #
  # Passe par le chemin standard PSDK (Scene_Map#setup_start_battle) au lieu
  # de $wild_battle.start_battle direct : setup_start_battle set @running =
  # false synchrone sur Scene_Map, mémorise le BGM, joue le SE de combat et
  # straighten le joueur — exactement comme tous les autres combats sauvages
  # (cf. register_battle_mode(0) dans pokemonsdk Scene_Map calling.rb). Le
  # chemin direct laissait Scene_Map en @running = true jusqu'au ensure de
  # fin d'update : race condition multi-facteur qui leakait une frame de
  # Battle::Scene partiellement initialisée dans le buffer en compilé.
  #
  # Garde de réentrance (defense-in-depth) : la clé est settée avant l'appel
  # à setup_start_battle, donc un 2e appel la même frame bail. Cf. README.md.
  #
  # @param data [Hash]
  # @return [void]
  def trigger_battle(data)
    return if @pending_result_key
    return unless $scene.is_a?(Scene_Map)

    pokemon = build_pokemon(data)
    @pending_result_key = data[:key]
    @pending_result_pokemon = pokemon
    battle_id = resolve_battle_id(data)
    freeze_event_position(event_for(data))
    $wild_battle.init_battle(pokemon)
    battle_info = $wild_battle.setup(battle_id)
    $scene.setup_start_battle(Battle::Scene, battle_info)
  end

  # Traite le résultat du dernier combat roaming (appelé via BattleEndPatch).
  # Ne résout que si le combat qui se termine est le combat roaming en cours
  # (identity-checked par roaming_battle?). Entrée résolue live par clé pour
  # que le flag caught atterrisse sur l'objet que la boucle update relit,
  # même après un synchronize en cours de combat.
  #
  # @param logic [Battle::Logic]
  # @return [void]
  def resolve_pending_result(logic)
    return unless @pending_result_key
    return unless roaming_battle?(logic)

    key = @pending_result_key
    @pending_result_key = nil
    @pending_result_pokemon = nil
    entry = entry_for(key)
    return unless entry

    handle_battle_result(entry, logic.battle_result, logic.battle_info.caught_pokemon)
  end

  # Le combat qui se termine est-il le combat roaming en cours ?
  # Utilise l'identité d'objet sur le PFM::Pokemon exact construit par
  # trigger_battle, pas une comparison d'espèce (ambiguë quand plusieurs
  # entrées partagent une espèce sur des paliers de badges différents).
  # Le foe capturé reste dans all_battlers (bank 1) avec son original
  # pointant sur l'objet construit → l'identity check tient aussi à la
  # capture. Cf. README.md.
  #
  # @param logic [Battle::Logic]
  # @return [Boolean]
  def roaming_battle?(logic)
    return false if logic.battle_info.trainer_battle?
    return false unless @pending_result_pokemon

    foe = logic.battler(1, 0)
    return true if foe && foe.original.equal?(@pending_result_pokemon)

    return logic.all_battlers.any? { |battler| battler && battler.bank != 0 && battler.original.equal?(@pending_result_pokemon) }
  end

  # battle_id de l'entrée, fallback sur le défaut du comportement.
  #
  # @param data [Hash]
  # @return [Integer]
  def resolve_battle_id(data)
    return data[:battle_id] || DEFAULT_BATTLE_IDS[data[:behavior]] || 1
  end

  # Nom du sprite OW à partir des resources de creature_form.
  #
  # @param data [Hash]
  # @return [String]
  def resolve_character_sprite(data)
    hash = current_pokemon_hash(data)
    resources = data_creature_form(hash[:id], hash[:form] || 0).resources
    filename = resources.character_shiny if data[:shiny]
    filename ||= resources.character
    return filename || '000'
  end

  # Configure le sprite et reset l'état runtime de l'event RMXP.
  #
  # @param data [Hash]
  # @return [void]
  def setup_event(data)
    event = event_for(data)
    return unless event

    sprite_name = resolve_character_sprite(data)
    event.set_appearance(sprite_name)
    event.opacity = 255
    data[:fled] = false
    data[:cried] = false
    data[:needs_battle] = false
  end

  # Marque une entrée comme capturée et erase son event.
  # Résolution live par clé pour que le flag atterrisse sur l'objet que la
  # boucle update relit, indépendamment d'un éventuel synchronize.
  #
  # @param key [Symbol]
  # @return [void]
  def mark_caught(key)
    entry = entry_for(key)
    return unless entry

    entry[:caught] = true
    event = event_for(entry)
    freeze_event_position(event)
    event&.erase
  end

  # Joue le cry d'une entrée roaming.
  #
  # @param data [Hash]
  # @return [void]
  def play_cry(data)
    hash = current_pokemon_hash(data)
    creature_form = data_creature_form(hash[:id], hash[:form] || 0)
    cry = creature_form&.resources&.cry
    return if cry.nil? || cry.empty?
    # La compilation met les noms audio en minuscules : sur Android (casse stricte), "GROOKEY.ogg" n'existe plus tel quel
    path = ["audio/se/cries/#{cry}", "audio/se/cries/#{cry.downcase}"].find { |cry_path| File.exist?(cry_path) }
    return unless path

    Audio.se_play(path, 100, 100)
  end

  # Traite l'issue d'un combat roaming.
  # - Capturé → retiré définitivement (caught)
  # - Victoire (KO), fuite joueur, fuite roaming → disparaît (fled)
  # - Défaite joueur → l'entrée reste disponible
  #
  # @param data [Hash]
  # @param battle_result [Integer] 0=victoire, 1=fuite joueur, 2=défaite, 3=fuite roaming
  # @param caught_pokemon [PFM::Pokemon, nil]
  # @return [void]
  def handle_battle_result(data, battle_result, caught_pokemon)
    if caught_pokemon
      mark_caught(data[:key])
    elsif [0, 1, 3].include?(battle_result)
      data[:fled] = true
      event = event_for(data)
      freeze_event_position(event)
      event&.erase
    end
  end

  # Réapplique le sprite si un refresh de page l'a wipe.
  #
  # @param data [Hash]
  # @param event [Game_Event]
  # @return [void]
  def ensure_sprite(data, event)
    expected_sprite = resolve_character_sprite(data)
    return if event.character_name == expected_sprite

    event.set_appearance(expected_sprite)
    event.opacity = 255 unless data[:behavior] == BEHAVIOR_FLEEING && data[:cried]
  end

  # Distance² entre deux Game_Character.
  #
  # @param character_a [Game_Character]
  # @param character_b [Game_Character]
  # @return [Integer]
  def squared_distance(character_a, character_b)
    delta_x = character_a.x - character_b.x
    delta_y = character_a.y - character_b.y
    return delta_x * delta_x + delta_y * delta_y
  end
end
