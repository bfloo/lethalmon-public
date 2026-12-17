module SlidePokemon
  module_function

  @last_setup_map_key = nil

  # Update per-frame de tous les slots de la map courante.
  # Lance le setup à la 1re frame de chaque visite de map.
  #
  # @return [void]
  def update_all
    auto_setup_if_needed
    return unless @zone

    apply_pending_dungeon_steps
    @slots.each { |slot| update_slot(slot) }
  end

  # Applique les pas de donjon dus aux rencontres, une fois de retour sur la map.
  #
  # Volontairement différé : la résolution du combat tourne dans BattleEndHandler, où $scene est
  # encore la Battle::Scene — handle_end_dungeon y afficherait son message de fin d'exploration
  # par-dessus la fin du combat.
  #
  # Chaque pas passe par apply_dungeon_step, le cœur de steps_dungeon. Le compteur ne peut donc pas
  # dépasser $game_variables[996], la fin d'exploration se déclenche pile dessus (objet
  # extension_dexplo compris), et les upgrades de réduction de pas s'appliquent normalement. Poser
  # directement le compteur sur la limite ne marcherait pas : la fin d'exploration n'est conclue
  # que par l'incrément qui l'atteint.
  #
  # apply_dungeon_step et non steps_dungeon : ce dernier commence par cant_process_event_tasks?,
  # qui est vrai pendant toute la glissade ($game_player.sliding) — un coût facturé ici serait
  # systématiquement ignoré.
  #
  # @return [void]
  def apply_pending_dungeon_steps
    return if @pending_dungeon_steps.to_i <= 0
    return if $game_temp.message_window_showing

    steps = @pending_dungeon_steps
    @pending_dungeon_steps = 0
    steps.times { PFM.game_state.apply_dungeon_step }
  end

  # Range tous les slots posés et relance un tirage complet dès la frame suivante, en repartant
  # de la position courante du joueur, puis facture le tour de pente en pas de donjon.
  #
  # Prévu pour le bouclage de pente : quand le joueur est téléporté du bas vers le haut, les
  # Pokémon et pokéballs manqués pendant la descente sont retirés et retirés au sort plus bas,
  # pour donner l'impression d'une glissade continue.
  #
  # À appeler APRÈS le Transfer Player : le tirage des cases dépend de la
  # position du joueur (distance mini + préférence pour les cases en contrebas).
  #
  # @param steps [Integer, nil] pas de donjon facturés pour ce tour ; nil retombe sur
  #   steps_per_loop de la zone, et 0 ne facture rien
  # @return [void]
  def reset_existing_pokemon(steps = nil)
    return unless @slots

    charge_dungeon_steps(steps || (@zone && @zone[:steps_per_loop]))
    @slots.each { |slot| park_slot(slot, 0) }
  end

  # Met des pas de donjon en attente (tour de pente, rencontre...). La glissade ne coûte rien
  # nativement — PSDK ne compte aucun pas tant que le joueur glisse — c'est donc aux systèmes de
  # la pente de facturer ce qu'ils veulent facturer.
  #
  # Mise en attente et non application directe : apply_dungeon_step peut conclure l'exploration et
  # afficher son message, ce qu'on ne veut ni en plein Transfer Player ni en pleine Battle::Scene.
  #
  # @param amount [Integer, nil]
  # @return [void]
  def charge_dungeon_steps(amount)
    amount = amount.to_i
    return if amount <= 0

    @pending_dungeon_steps = @pending_dungeon_steps.to_i + amount
  end

  # Diagnostic à appeler depuis la console debug ou un Script Call :
  #   p SlidePokemon.debug_report
  #
  # @return [Hash]
  def debug_report
    auto_setup_if_needed
    return {
      map_id: $game_map.map_id,
      zone_trouvee: !@zone.nil?,
      events_slot: (@slots || []).size,
      cases_de_spawn: (@spawn_tiles || []).size,
      slots_par_type: (@slots || []).group_by { |slot| slot[:kind] }.transform_values(&:size),
      elements_places: (@slots || []).count { |slot| slot[:sprite] },
      badges: $game_variables[Yuki::Var::Badge_Count]
    }
  end

  # (Re)construit l'état de la map à la 1re frame sur cette map (ou après reload
  # / soft reset). Suit map_id ET object_id, comme RoamingPokemon : un soft reset
  # garde le même map_id mais change l'objet $game_map.
  #
  # Rien n'est persisté en save : tout est retiré à chaque arrivée sur la map.
  #
  # @return [void]
  def auto_setup_if_needed
    map_key = [$game_map.object_id, $game_map.map_id]
    return if @last_setup_map_key == map_key

    @last_setup_map_key = map_key
    @pending_event_id = nil
    @pending_pokemon = nil
    @touched_event_id = nil
    @pending_dungeon_steps = 0
    @zone = zone_for_current_map
    @spawn_tiles = @zone ? scan_spawn_tiles(@zone) : []
    @slots = @zone ? build_slots : []
    @slots.each { |slot| park_slot(slot, 0) } # 0 : tout se remplit dès la première frame sur la map
  end

  # Zone enregistrée correspondant à la map courante.
  #
  # @return [Hash, nil]
  def zone_for_current_map
    return META[:SLIDE_POKEMON].find { |zone| Array(zone[:map_id]).include?($game_map.map_id) }
  end

  # Toutes les cases de la map portant le SystemTag de la zone (et son
  # terrain_tag si configuré).
  #
  # Comparaison sur system_tag (tag du dessus) et non system_tag_here? : une case
  # dont le tag de glissade est recouvert par un autre tag ne fait pas glisser le
  # joueur, elle ne doit donc pas accueillir de spawn.
  #
  # @param zone [Hash]
  # @return [Array<Array<Integer>>] liste de [x, y]
  def scan_spawn_tiles(zone)
    system_tag = resolve_system_tag(zone[:system_tag])
    terrain_tag = zone[:terrain_tag]
    game_map = $game_map
    tiles = []
    game_map.width.times do |x|
      game_map.height.times do |y|
        next unless game_map.system_tag(x, y) == system_tag
        next unless terrain_tag.nil? || game_map.terrain_tag(x, y) == terrain_tag

        tiles << [x, y]
      end
    end
    return tiles
  end

  # Résout un SystemTag donné par Symbol au runtime (évite toute dépendance à
  # l'ordre de chargement des dossiers scripts/).
  #
  # @param system_tag [Symbol, Integer]
  # @return [Integer]
  def resolve_system_tag(system_tag)
    return GameData::SystemTags.const_get(system_tag) if system_tag.is_a?(Symbol)

    return system_tag
  end

  # Construit un slot par event portant l'un des Script Calls de SLOT_SCRIPT_CALLS.
  # Le nombre d'events placés en RMXP définit le nombre d'éléments simultanés, type par type.
  #
  # @return [Array<Hash>]
  def build_slots
    return scan_slot_events.map do |event_id, kind|
      next { event_id: event_id, kind: kind, pokemon: nil, sprite: nil } # park_slot pose le timer
    end
  end

  # Scanne la page active de chaque event à la recherche d'un Script Call connu.
  # Page active uniquement (game_event.list), comme RoamingPokemon : un event
  # multi-pages n'expose son slot que sur la page concernée.
  #
  # @return [Hash{Integer => Symbol}] event_id => type de slot
  def scan_slot_events
    result = {}
    $game_map.events.each do |event_id, game_event|
      commands = game_event.list
      next unless commands

      kind = commands.filter_map { |command| slot_kind_for(command) }.first
      next unless kind

      result[event_id] = kind
    end
    return result
  end

  # @param command [RPG::EventCommand]
  # @return [Symbol, nil] type de slot marqué par ce Call Script
  def slot_kind_for(command)
    return nil unless SCRIPT_COMMAND_CODES.include?(command.code)

    script = command.parameters[0].to_s
    return SLOT_SCRIPT_CALLS.find { |call, _kind| script.include?(call) }&.last
  end

  # @param slot [Hash]
  # @return [Game_Event, nil]
  def event_for(slot)
    return $game_map.events[slot[:event_id]]
  end

  # @param event_id [Integer]
  # @return [Hash, nil]
  def slot_for(event_id)
    return (@slots || []).find { |slot| slot[:event_id] == event_id }
  end

  # Update per-frame d'un slot : entretien du sprite et ramassage quand il est occupé,
  # décompte du timer de réapparition sinon.
  #
  # @param slot [Hash]
  # @return [void]
  def update_slot(slot)
    if slot[:sprite]
      ensure_sprite(slot)
      return collect_slot(slot) if pickup?(slot) && player_on_slot?(slot)

      return
    end

    slot[:respawn_timer] -= 1
    spawn_slot(slot) if slot[:respawn_timer] <= 0
  end

  # @param slot [Hash]
  # @return [Boolean] le slot est-il un objet à ramasser (par opposition à un Pokémon) ?
  def pickup?(slot)
    return slot[:kind] != :pokemon
  end

  # Le joueur est-il sur la case du slot ? C'est ce test, et non le trigger Player Touch, qui
  # ramasse les objets pendant une glissade : PSDK saute update_check_trigger tant que @sliding
  # est vrai, donc aucun trigger de contact ne part pendant la descente.
  #
  # @param slot [Hash]
  # @return [Boolean]
  def player_on_slot?(slot)
    event = event_for(slot)
    return false unless event

    return event.x == $game_player.x && event.y == $game_player.y
  end

  # Réapplique le sprite si un refresh de page RMXP l'a wipe (le refresh
  # repose la graphic de la page, il ne déplace pas l'event).
  #
  # @param slot [Hash]
  # @return [void]
  def ensure_sprite(slot)
    event = event_for(slot)
    return unless event
    return if event.character_name == slot[:sprite]

    apply_slot_appearance(event, slot)
  end

  # Apparence commune au spawn et à la remise en état : un objet doit aussi rester traversable,
  # un refresh de page reposant la configuration de la page RMXP.
  #
  # @param event [Game_Event]
  # @param slot [Hash]
  # @return [void]
  def apply_slot_appearance(event, slot)
    event.set_appearance(slot[:sprite])
    event.opacity = 255
    event.through = true if pickup?(slot)
  end

  # Fait apparaître un Pokémon ou un objet sur le slot, selon son type. Sans case valide
  # disponible (joueur trop proche de tout), réessaye un peu plus tard.
  #
  # @param slot [Hash]
  # @return [void]
  def spawn_slot(slot)
    event = event_for(slot)
    tile = event && pick_spawn_tile
    sprite = tile && spawn_sprite(slot)
    return slot[:respawn_timer] = RETRY_SPAWN_DELAY unless sprite

    slot[:sprite] = sprite # constant pour ce spawn, ensure_sprite le relit chaque frame
    event.no_slide = true
    event.particles_disabled = true # moveto pousse une particule : pas de trace de glissade sous un slot
    event.moveto(*tile)
    apply_slot_appearance(event, slot)
    event.turn_down # straighten ne touche pas @direction : sans ça l'event garde le sens où le
                     # contact au combat précédent l'a tourné (face au joueur)
    event.straighten
  end

  # Prépare le contenu du slot et renvoie le charset à afficher. Pour un Pokémon, c'est la
  # génération de la créature qui décide du sprite ; pour un objet, c'est une simple config.
  #
  # @param slot [Hash]
  # @return [String, nil] nil si le slot ne peut rien accueillir
  def spawn_sprite(slot)
    return pickup_config[:charset] if pickup?(slot)

    pokemon = build_pokemon
    return nil unless pokemon

    slot[:pokemon] = pokemon
    return pokemon.character_name
  end

  # Range un slot hors de la map (sprite vidé) et arme sa réapparition. Contrairement à
  # Game_Event#erase, l'opération est réversible : la page reste active et l'event peut resservir
  # au prochain spawn. moveto synchronise aussi real_x/real_y, qu'erase laisse désynchronisés.
  #
  # Le timer est posé ici plutôt que par les appelants : un slot rangé a toujours un délai avant
  # de revenir, ce qui rend update_slot inconditionnel.
  #
  # @param slot [Hash]
  # @param respawn_timer [Integer] frames avant réapparition (0 = dès la frame suivante)
  # @return [void]
  def park_slot(slot, respawn_timer = @zone[:respawn_delay] || DEFAULT_RESPAWN_DELAY)
    slot[:pokemon] = nil
    slot[:sprite] = nil
    slot[:respawn_timer] = respawn_timer
    event = event_for(slot)
    return unless event

    event.moveto(*PARKING_POSITION)
    event.set_appearance(nil.to_s)
  end

  # Tire une case de spawn : assez loin du joueur, libre, suffisamment écartée
  # des Pokémon déjà posés, et de préférence devant lui (plus bas) pour qu'il ait
  # le temps de la voir arriver et de l'esquiver en glissant.
  #
  # @return [Array<Integer>, nil] [x, y]
  def pick_spawn_tile
    min_distance = @zone[:min_spawn_distance] || DEFAULT_MIN_SPAWN_DISTANCE
    min_spacing = @zone[:min_spawn_spacing] || DEFAULT_MIN_SPAWN_SPACING
    player_x = $game_player.x
    player_y = $game_player.y
    occupied = occupied_positions
    spawned = spawned_positions
    # Cheapest test first: the distance check is pure arithmetic and rejects most of the map,
    # so the two scans below only run on the handful of tiles that survive it.
    candidates = @spawn_tiles.reject do |(x, y)|
      next true if (x - player_x).abs + (y - player_y).abs < min_distance
      next true if spawned.any? { |(sx, sy)| (x - sx).abs < min_spacing && (y - sy).abs < min_spacing }

      next occupied.include?([x, y])
    end
    ahead = candidates.select { |(_x, y)| y > player_y }
    return (ahead.empty? ? candidates : ahead).sample
  end

  # Cases des slots actuellement posés, Pokémon comme objets : c'est ce qui fait que l'écart
  # minimal vaut entre tous les types (les slots rangés sont hors map et n'ont pas de sprite,
  # ils ne comptent pas).
  #
  # @return [Array<Array<Integer>>]
  def spawned_positions
    return @slots.each_with_object([]) do |slot, positions|
      next unless slot[:sprite]

      event = event_for(slot)
      next unless event

      positions << [event.x, event.y]
    end
  end

  # Cases occupées par le joueur ou par un event bloquant.
  #
  # @return [Array<Array<Integer>>]
  def occupied_positions
    positions = $game_map.events.each_value.reject(&:through).map { |event| [event.x, event.y] }
    positions << [$game_player.x, $game_player.y]
    return positions
  end

  # Construit le Pokémon d'un spawn (entrée tirée dans le pool du palier de
  # badges courant, niveau selon les badges et les pas faits). En mode Randomizer, il est
  # remplacé dès le spawn pour que le sprite et le combat concordent.
  #
  # @return [PFM::Pokemon, nil]
  def build_pokemon
    entry = random_pool_entry
    return nil unless entry

    species, form = species_and_form(entry)
    hash = { id: species, level: spawn_level }
    hash[:form] = form if form
    return PFM.game_state.randomizer.randomize_wild(PFM::Pokemon.generate_from_hash(hash))
  end

  # Entrée tirée dans le pool du palier de badges courant (clampé sur le plus
  # haut palier défini). Une entrée est soit une espèce seule (Symbol), soit
  # [espèce, form] pour cibler une forme précise (ex: [:yamask, 1]).
  #
  # Le palier de badge peut pointer soit sur un array plat (tirage uniforme,
  # comportement historique), soit sur une config à tiers de rareté (cf.
  # pick_rarity_tier) dont les % évoluent avec les pas déjà faits dans le
  # donjon courant.
  #
  # @return [Symbol, Array(Symbol, Integer), nil]
  def random_pool_entry
    pool = @zone[:pool]
    return nil if pool.nil? || pool.empty?

    badge_count = $game_variables[Yuki::Var::Badge_Count].to_i
    fallback_key = pool.keys.grep(Integer).max
    entries = pool[badge_count] || pool[fallback_key]
    return nil if entries.nil?
    return entries.sample if entries.is_a?(Array)
    return nil unless entries.is_a?(Hash) # config mal formée (ex: entrée oubliée hors tableau) : pas de crash, pas de spawn

    tier = pick_rarity_tier(entries)
    return tier && Array(tier[:pool]).sample
  end

  # Tire un tier de rareté selon des poids qui interpolent linéairement entre
  # tier[:start] (0 pas dans le donjon) et tier[:end] (config[:max_steps] pas
  # ou plus). tier[:end] par défaut à tier[:start] (poids constant).
  #
  # @param config [Hash] palier de badge au format { max_steps:, tiers: [{ start:, end:, pool: [...] }, ...] }
  # @return [Hash, nil] le tier tiré (avec sa clé :pool), nil si aucun tier défini
  def pick_rarity_tier(config)
    tiers = config[:tiers]
    return nil unless tiers.is_a?(Array)

    tiers = tiers.select { |tier| tier.is_a?(Hash) } # ignore une entrée mal formée (ex: symbole oublié hors d'un pool:) plutôt que planter
    return nil if tiers.empty?

    ratio = dungeon_progress_ratio(config[:max_steps])
    weights = tiers.map { |tier| interpolate(tier, ratio) }
    total = weights.sum
    return tiers.sample if total <= 0

    roll = rand * total
    tiers.each_with_index do |tier, i|
      roll -= weights[i]
      return tier if roll <= 0
    end
    return tiers.last
  end

  # Valeur entre config[:start] (0 pas) et config[:end] (fin du donjon) : poids d'un tier de rareté,
  # décalage de niveau. end vaut start par défaut (valeur constante).
  #
  # @param config [Hash] { start:, end: }
  # @param ratio [Float] avancement du donjon entre 0.0 (0 pas) et 1.0 (fin)
  # @return [Float]
  def interpolate(config, ratio)
    start = config[:start].to_f
    finish = (config[:end] || config[:start]).to_f
    return start + (finish - start) * ratio
  end

  # @param max_steps [Integer, nil]
  # @return [Float] 0.0 à 0 pas, 1.0 à max_steps pas ou plus (0.0 si max_steps absent/nul)
  def dungeon_progress_ratio(max_steps)
    return 0.0 unless max_steps && max_steps > 0

    return (PFM.game_state.dungeon_steps.to_i / max_steps.to_f).clamp(0.0, 1.0)
  end

  # @param entry [Symbol, Array(Symbol, Integer)]
  # @return [Array(Symbol, Integer, nil)] espèce et form (nil si non précisée)
  def species_and_form(entry)
    return entry.is_a?(Array) ? entry : [entry, nil]
  end

  # Niveau du spawn : tiré dans la plage du palier de badges (clampé sur la dernière plage de
  # levels), décalé selon les pas faits dans le donjon (cf. level_progress_offset).
  #
  # @return [Integer]
  def spawn_level
    levels = @zone[:levels] || DEFAULT_LEVELS
    range = levels[$game_variables[Yuki::Var::Badge_Count].to_i.clamp(0, levels.size - 1)]
    return (rand(range) + level_progress_offset).clamp(MIN_LEVEL, MAX_LEVEL)
  end

  # Décalage des niveaux interpolé entre start (0 pas dans le donjon) et end (steps pas ou plus).
  #
  # @return [Integer]
  def level_progress_offset
    progress = DEFAULT_LEVEL_PROGRESS.merge(@zone[:level_progress] || {})
    return interpolate(progress, dungeon_progress_ratio(progress[:steps])).round
  end

  # Config de la pokéball au sol, defaults compris.
  #
  # @return [Hash]
  def pickup_config
    return DEFAULT_PICKUP_CONFIG.merge(@zone[:pickup] || {})
  end

  # Ramasse la pokéball d'un slot : son contenu est tiré maintenant (steps_chance % de pas,
  # sinon un objet), puis le slot est vidé et sa réapparition armée, comme après un combat.
  #
  # Le tirage a lieu au ramassage et non au spawn : toutes les pokéballs se ressemblent sur la
  # pente, la surprise est à l'ouverture.
  #
  # @param slot [Hash]
  # @return [void]
  def collect_slot(slot)
    config = pickup_config
    if rand(100) < config[:steps_chance].to_i
      give_steps_reward(config)
    else
      give_item_reward(config)
      charge_dungeon_steps(config[:item_steps_cost]) # jamais facturé sur la branche "pas" ci-dessus
    end
    se = @zone.key?(:pickup_se) ? @zone[:pickup_se] : DEFAULT_PICKUP_SE
    Audio.se_play(se) if se
    park_slot(slot)
  end

  # Ramassage déclenché par le Script Call de l'event (trigger Player Touch), c'est-à-dire quand
  # le joueur marche sur l'objet sans glisser. Pendant une glissade, c'est update_slot qui s'en
  # charge (cf. player_on_slot?).
  #
  # @param event_id [Integer]
  # @return [void]
  def collect_event(event_id)
    slot = slot_for(event_id)
    return unless slot && slot[:sprite] && pickup?(slot)

    collect_slot(slot)
  end

  # Objet aléatoire tiré par ItemRandomizer selon le nombre de badges, comme pick_item_randomized,
  # mais sans le message bloquant : le bandeau le remplace.
  #
  # @param config [Hash]
  # @return [void]
  def give_item_reward(config)
    badge_count = $game_variables[Yuki::Var::Badge_Count].to_i
    item, quantity = ItemRandomizer.pick_item_random(badge_count, config[:type_override],
                                                     config[:quantity_probs] || ItemRandomizer::DEFAULT_QUANTITY_PROBS)
    $bag.add_item(item, quantity)
    $game_variables[Yuki::Var::Picked_Item] += 1
    show_pickup_banner(format('%<name>s x%<count>d', name: data_item(item).name, count: quantity), item)
  end

  # Pas d'exploration, comme pick_steps, mais sans le message ni le jingle.
  #
  # @param config [Hash]
  # @return [void]
  def give_steps_reward(config)
    count = config[:steps_count]
    $game_variables[config[:steps_variable_id]] += count
    $game_variables[Yuki::Var::Picked_Item] += 1
    label = config[:steps_label] || ext_text(9000, 173) # resolved now, not at config load, so it follows the current language
    show_pickup_banner(format(label, count))
  end

  # Affiche le bandeau de ramassage, s'il y a bien une map sous les yeux du joueur.
  #
  # @param text [String]
  # @param item [Symbol, nil]
  # @return [void]
  def show_pickup_banner(text, item = nil)
    return unless $scene.is_a?(Scene_Map)

    $scene.spriteset.show_pickup_banner(text, item)
  end

  # Affiche le bandeau de tuto de déplacement pendant la glissade (touches LEFT/RIGHT de part et
  # d'autre du texte), s'il y a bien une map sous les yeux du joueur.
  #
  # @return [void]
  def show_slide_move_tutorial
    return unless $scene.is_a?(Scene_Map)

    $scene.spriteset.show_slide_move_tutorial_banner(ext_text(9000, 174))
  end

  # Mémorise l'event touché par le joueur (appelé par le Script Call du trigger
  # Event Touch). Le combat lui-même est lancé par le parallel process : source
  # unique d'init combat, pas de double Battle::Scene possible (cf. README de
  # RoamingPokemon).
  #
  # @param event_id [Integer]
  # @return [void]
  def mark_needs_battle(event_id)
    @touched_event_id = event_id
  end

  # Consomme le contact mémorisé et renvoie le slot correspondant.
  #
  # Aucun combat tant qu'une fenêtre de message est ouverte. Le contact est
  # consommé AVANT ce refus : sinon un contact survenu juste avant l'ouverture
  # du message resterait latché et partirait en combat à sa fermeture. Le joueur
  # toujours collé au Pokémon en repose un à la frame suivante.
  #
  # @return [Hash, nil]
  def find_pending_battle
    event_id = @touched_event_id
    @touched_event_id = nil
    return nil if event_id.nil? || $game_temp.message_window_showing

    slot = slot_for(event_id)
    return slot && slot[:pokemon] ? slot : nil
  end

  # Lance le combat via le chemin standard PSDK (Scene_Map#setup_start_battle),
  # comme RoamingPokemon : passer par $wild_battle.start_battle direct laisse
  # Scene_Map en @running = true et leake une frame de Battle::Scene en compilé.
  #
  # L'event_id (et non le Hash du slot) sert de référence pour la résolution
  # post-combat, pour rester valide même si les slots sont reconstruits.
  #
  # @param slot [Hash]
  # @return [void]
  def trigger_battle(slot)
    return if @pending_event_id
    return unless $scene.is_a?(Scene_Map)

    pokemon = slot[:pokemon]
    return unless pokemon

    @pending_event_id = slot[:event_id]
    @pending_pokemon = pokemon
    freeze_event_position(event_for(slot))
    $wild_battle.init_battle(pokemon)
    battle_info = $wild_battle.setup(@zone[:battle_id] || DEFAULT_BATTLE_ID)
    $scene.setup_start_battle(Battle::Scene, battle_info)
  end

  # Fige l'event sur sa case avant le combat : un event en plein mouvement
  # contamine le snapshot pris par Battle::Visual.
  #
  # @param event [Game_Event, nil]
  # @return [void]
  def freeze_event_position(event)
    return unless event

    event.moveto(event.x, event.y)
    event.straighten
  end

  # Traite le résultat du combat (appelé via BattleEndPatch).
  # Le slot est toujours libéré, y compris sur défaite du joueur : le laisser
  # occupé rendrait la case infranchissable et re-déclencherait le combat en
  # boucle si le joueur reste sur la map.
  #
  # Le coût en pas de donjon est mis en attente ici et appliqué au retour sur la
  # map (cf. apply_pending_dungeon_steps).
  #
  # @param logic [Battle::Logic]
  # @return [void]
  def resolve_pending_result(logic)
    return unless @pending_event_id
    return unless slide_battle?(logic)

    slot = slot_for(@pending_event_id)
    @pending_event_id = nil
    @pending_pokemon = nil
    return unless slot

    park_slot(slot)
    charge_dungeon_steps(@zone[:steps_per_encounter] || DEFAULT_STEPS_PER_ENCOUNTER)
  end

  # Le combat qui se termine est-il celui d'un spawn de la zone ?
  # Identité d'objet sur le PFM::Pokemon exact construit par trigger_battle :
  # plusieurs spawns peuvent partager une espèce, la comparaison par espèce
  # serait ambiguë. Le foe capturé reste dans all_battlers avec son original
  # pointant sur l'objet construit.
  #
  # @param logic [Battle::Logic]
  # @return [Boolean]
  def slide_battle?(logic)
    return false if logic.battle_info.trainer_battle?
    return false unless @pending_pokemon

    foe = logic.battler(1, 0)
    return true if foe && foe.original.equal?(@pending_pokemon)

    return logic.all_battlers.any? { |battler| battler && battler.bank != 0 && battler.original.equal?(@pending_pokemon) }
  end
end
