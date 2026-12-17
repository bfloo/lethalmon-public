module DungeonSpawns
  # Élément apparu (state : :fade_in, :alive, :fade_out, :done ; life et move_timer en frames ;
  # time : moment du tier d'origine, le Pokémon s'en va quand ce moment est passé ;
  # announced : son shiny déjà joué)
  Spawn = Struct.new(:kind, :event, :zone, :pokemon, :life, :state, :move_timer, :time, :announced)

  # Méthode de déplacement => décalage [x, y]
  MOVES = { move_down: [0, 1], move_left: [-1, 0], move_right: [1, 0], move_up: [0, -1] }
  # Couches d'apparition des Pokémon : la terre ferme et l'eau (WATER_TAGS) ont chacune leur maximum, leur chance
  # et leur pity, pour que l'eau (Pass Surf) ne prenne pas la place des Pokémon de la terre ferme
  LAYERS = %i[land water]

  module_function

  # Update des spawns (chaque frame de la map, après la logique des events)
  def update
    sync_map
    return unless @config

    calm = calm?
    time = time_of_day
    @spawns.each_value { |spawn| update_spawn(spawn, calm, time) }
    remove_done if @spawns.any? { |_, spawn| spawn.state == :done }
    return fade_out_all unless spawning_allowed?
    return unless calm

    @clock += 1
    return if @clock < FRAMES_PER_SECOND

    @clock = 0
    update_player_motion
    LAYERS.each { |layer| roll_pokemon(layer) }
    balls = @config[:balls]
    try_spawn_ball(balls) if balls && count(:ball) < balls[:max] && rand(100) < balls[:spawn_chance]
    try_spawn_orb(time)
    try_spawn_spiritomb
  end

  # Réinitialise l'état quand $game_map.events change (changement de map, chargement, défaite)
  def sync_map
    events = $game_map.events
    return if @events.equal?(events)

    @events = events
    @spawns = {}
    @battle_spawn = nil
    @clock = 0
    @pokemon_misses = LAYERS.to_h { |layer| [layer, 0] }
    @player_pos = nil
    @motion = [0, 0]
    @next_id = FIRST_EVENT_ID
    @config = REGISTRY[$game_map.map_id]
    @config[:zones].each { |zone| zone[:system_tag_id] ||= system_tag_id(zone[:system_tag]) } if @config
  end

  # @param system_tag [Symbol]
  # @return [Integer, nil] nil si le SystemTag n'existe pas
  def system_tag_id(system_tag)
    return GameData::SystemTags.const_get(system_tag)
  rescue NameError, TypeError
    log_error("DungeonSpawns : SystemTag inconnu #{system_tag.inspect}, zone ignorée")
    return nil
  end

  # @return [Boolean] de nouveaux éléments peuvent apparaître
  def spawning_allowed?
    return true unless @config[:require_timer]

    return DungeonTimer.running?
  end

  # Moment de la journée d'après l'heure du jeu (celle du cycle accéléré dans un donjon qui en a un)
  # @return [Symbol, nil] :day ou :night ; nil si l'heure ne tourne pas (switch TJN_Enabled OFF)
  def time_of_day
    return nil unless $game_switches[Yuki::Sw::TJN_Enabled]

    tone = $game_variables[Yuki::Var::TJN_Tone]
    return TIMES.find { |_, tones| tones.include?(tone) }&.first
  end

  # @return [Boolean] ni event, ni message, ni transfert en cours
  def calm?
    return !$game_system.map_interpreter.running? && !$game_temp.message_window_showing && !$game_temp.player_transferring
  end

  # @param kind [Symbol]
  # @return [Integer]
  def count(kind)
    return @spawns.each_value.count { |spawn| spawn.kind == kind && spawn.state != :done }
  end

  # @param layer [Symbol] :land ou :water
  # @return [Integer] Pokémon en place dans cette couche
  def count_pokemon(layer)
    return @spawns.each_value.count { |spawn| spawn.kind == :pokemon && spawn.state != :done && layer_of(spawn.zone) == layer }
  end

  # @param zone [Hash]
  # @return [Symbol] :water pour une zone d'eau, sinon :land
  def layer_of(zone)
    return WATER_TAGS.include?(zone[:system_tag]) ? :water : :land
  end

  # @param layer [Symbol]
  # @return [Array(Integer, Integer)] maximum de Pokémon et % de chance de départ de la couche
  def layer_settings(layer)
    return @config[:water].values_at(:max, :spawn_chance) if layer == :water

    return @config.values_at(:max_pokemon, :spawn_chance)
  end

  # @param layer [Symbol]
  # @return [Boolean] la couche a au moins une zone accessible (sans Pass Surf : pas de tirage dans l'eau)
  def layer_reachable?(layer)
    return @config[:zones].any? { |zone| layer_of(zone) == layer && zone_active?(zone) }
  end

  # Fait disparaître tout ce qui est en place
  def fade_out_all
    @spawns.each_value { |spawn| spawn.state = :fade_out if spawn.state == :fade_in || spawn.state == :alive }
  end

  # @param spawn [Spawn]
  # @param calm [Boolean]
  # @param time [Symbol, nil] moment de la journée
  def update_spawn(spawn, calm, time)
    return if spawn.state == :done || engaged?(spawn)

    event = spawn.event
    return spawn.state = :done if too_far?(event)

    case spawn.state
    when :fade_in
      announce_shiny(spawn)
      event.opacity = [event.opacity + fade_step, 255].min
      spawn.state = :alive if event.opacity == 255
    when :alive
      announce_shiny(spawn)
      spawn.life -= 1
      spawn.state = :fade_out if spawn.life <= 0 || (time && spawn.time && spawn.time != time)
      update_wander(spawn) if spawn.kind == :pokemon && calm
    when :fade_out
      event.opacity = [event.opacity - fade_step, 0].max
      spawn.state = :done if event.opacity == 0
    end
  end

  # Joue le son shiny quand le Pokémon entre à l'écran (pas avant : le joueur saurait qu'il y en a un
  # sans pouvoir le trouver)
  # @param spawn [Spawn]
  def announce_shiny(spawn)
    return if spawn.announced || !spawn.pokemon&.shiny?

    event = spawn.event
    return unless on_screen?(event.x, event.y)

    spawn.announced = true
    shiny_se = @config[:shiny_se]
    Audio.se_play("audio/se/#{shiny_se}") if shiny_se
  end

  # Cases visibles (bornes incluses)
  # @return [Array(Integer, Integer, Integer, Integer)] gauche, haut, droite, bas
  def screen_rect
    left = ($game_map.display_x / 128).floor
    top = ($game_map.display_y / 128).floor
    return [left, top, left + Game_Map::NUM_TILE_VIEW_X - 1, top + Game_Map::NUM_TILE_VIEW_Y - 1]
  end

  # @return [Boolean]
  def on_screen?(x, y)
    left, top, right, bottom = screen_rect
    return x.between?(left, right) && y.between?(top, bottom)
  end

  # @return [Integer] pas d'opacité par frame
  def fade_step
    return (255.0 / @config[:fade_frames].clamp(1, 255)).ceil
  end

  # L'event est utilisé par l'Interpreter (à ne pas retirer : command_end appelle unlock dessus)
  # @param spawn [Spawn]
  # @return [Boolean]
  def engaged?(spawn)
    event = spawn.event
    interpreter = $game_system.map_interpreter
    return event.starting || event.lock? || (interpreter.running? && interpreter.event_id == event.id)
  end

  # @param event [Game_Event]
  # @return [Boolean]
  def too_far?(event)
    radius = @config[:despawn_radius]
    return (event.x - $game_player.x).abs > radius || (event.y - $game_player.y).abs > radius
  end

  # Un pas au hasard, uniquement vers une case de la même zone
  # @param spawn [Spawn]
  def update_wander(spawn)
    event = spawn.event
    return if event.moving? || (spawn.move_timer -= 1) > 0

    spawn.move_timer = wander_delay
    move, (dx, dy) = MOVES.to_a.sample
    return unless zone_at(event.x + dx, event.y + dy).equal?(spawn.zone)

    event.send(move)
  end

  # @return [Integer] frames avant le prochain pas
  def wander_delay
    return (@config[:wander][:frequency] * FRAMES_PER_SECOND * rand(0.5..1.5)).round
  end

  # Zone de la case (un terrain_tag précis passe avant une zone tout terrain)
  # @return [Hash, nil]
  def zone_at(x, y)
    game_map = $game_map
    return nil unless game_map.valid?(x, y)

    tag = game_map.system_tag(x, y)
    zones = @config[:zones].select { |zone| zone[:system_tag_id] == tag }
    return nil if zones.empty?

    terrain = game_map.terrain_tag(x, y)
    return zones.find { |zone| zone[:terrain_tag] == terrain } || zones.find { |zone| zone[:terrain_tag].nil? }
  end

  # @return [Boolean] la zone est accessible (objet requis)
  def zone_active?(zone)
    item = zone[:requires_item]
    return item.nil? || $bag.has_item?(item)
  end

  # Case tirée au hasard : dans le rayon d'apparition, ou juste hors écran devant le joueur
  # @param ahead [Boolean] tirer devant le joueur (s'il est en mouvement)
  # @yieldreturn [Boolean] la case convient
  # @return [Array(Integer, Integer), nil]
  def pick_tile(ahead: false)
    SPAWN_ATTEMPTS.times do
      x, y = ahead ? tile_ahead : tile_around
      next unless x && yield(x, y) && free_tile?(x, y)

      return [x, y]
    end
    return nil
  end

  # @return [Array(Integer, Integer), nil] case du rayon d'apparition (nil : trop près du joueur)
  def tile_around
    radius = @config[:spawn_radius]
    x = $game_player.x + rand(-radius..radius)
    y = $game_player.y + rand(-radius..radius)
    return nil if (x - $game_player.x).abs + (y - $game_player.y).abs < @config[:min_distance]

    return [x, y]
  end

  # Case de la bande de AHEAD_BAND cases juste après le bord de l'écran vers lequel va le joueur (le bord
  # vertical ou horizontal au prorata du déplacement), hors du couloir devant lui et en deçà du rayon de disparition
  # @return [Array(Integer, Integer), nil]
  def tile_ahead
    dx, dy = @motion
    left, top, right, bottom = screen_rect
    player_x = $game_player.x
    player_y = $game_player.y
    if rand * (dx.abs + dy.abs) < dx.abs
      x = dx > 0 ? right + rand(1..AHEAD_BAND) : left - rand(1..AHEAD_BAND)
      y = rand((top - AHEAD_BAND)..(bottom + AHEAD_BAND))
      return nil if (y - player_y).abs <= PATH_CORRIDOR
    else
      y = dy > 0 ? bottom + rand(1..AHEAD_BAND) : top - rand(1..AHEAD_BAND)
      x = rand((left - AHEAD_BAND)..(right + AHEAD_BAND))
      return nil if (x - player_x).abs <= PATH_CORRIDOR
    end
    return nil if [(x - player_x).abs, (y - player_y).abs].max > @config[:despawn_radius] - DESPAWN_MARGIN

    return [x, y]
  end

  # Déplacement du joueur depuis la seconde précédente
  def update_player_motion
    position = [$game_player.x, $game_player.y]
    last = @player_pos || position
    @player_pos = position
    @motion = [position[0] - last[0], position[1] - last[1]]
  end

  # @return [Boolean] le joueur a parcouru au moins MOVING_TILES cases dans la dernière seconde
  def player_moving?
    return @motion.sum(&:abs) >= MOVING_TILES
  end

  # @return [Boolean] case praticable, sans joueur, à min_spacing de tout event
  def free_tile?(x, y)
    game_map = $game_map
    return false unless game_map.valid?(x, y) && game_map.passable?(x, y, 0)
    return false if $game_player.x == x && $game_player.y == y

    spacing = @config[:min_spacing]
    return game_map.events.each_value.none? { |event| (event.x - x).abs < spacing && (event.y - y).abs < spacing }
  end

  # Tirage de la seconde pour une couche (le compteur de pity est en pause tant que son maximum est atteint).
  # En mouvement : apparitions devant le joueur, plus une de rattrapage par tranche de CATCH_UP_SLOTS places libres
  # @param layer [Symbol] :land ou :water
  def roll_pokemon(layer)
    missing = layer_settings(layer).first - count_pokemon(layer)
    return if missing <= 0 || !layer_reachable?(layer)

    ahead = player_moving?
    spawned = rand(100) < pity_chance(layer) && try_spawn_pokemon(layer, ahead)
    (ahead ? missing / CATCH_UP_SLOTS : 0).times { spawned = try_spawn_pokemon(layer, true) || spawned }
    @pokemon_misses[layer] = spawned ? 0 : [@pokemon_misses[layer] + 1, PITY_SECONDS - 1].min
  end

  # @param layer [Symbol]
  # @return [Float] % de chance de la seconde en cours : spawn_chance de la couche, puis montée linéaire jusqu'à 100
  def pity_chance(layer)
    base = layer_settings(layer).last
    return base + (100 - base) * @pokemon_misses[layer].fdiv(PITY_SECONDS - 1)
  end

  # Fait apparaître un Pokémon de la couche (la zone du joueur pèse player_zone_weight fois plus si elle est de
  # cette couche ; une case dont le tirage ne donne rien, tier vide compris, est écartée au profit d'une autre)
  # @param layer [Symbol] :land ou :water
  # @param ahead [Boolean] devant le joueur, sinon (ou si rien ne convient devant, ex. bord de map) dans le rayon
  # @return [Boolean] un Pokémon est apparu (sinon la pity continue de monter)
  def try_spawn_pokemon(layer, ahead = false)
    player_zone = zone_at($game_player.x, $game_player.y)
    player_zone = nil if player_zone && layer_of(player_zone) != layer
    badges = $game_variables[Yuki::Var::Badge_Count].to_i
    time = time_of_day
    zone = tier = entry = nil
    suitable = lambda do |x, y|
      next false unless (zone = zone_at(x, y)) && layer_of(zone) == layer && zone_active?(zone)
      next false unless player_zone.nil? || zone.equal?(player_zone) || rand * @config[:player_zone_weight] < 1

      tier, entry = Pools.pick(zone, badges, time)
      next !entry.nil?
    end
    tile = (ahead && pick_tile(ahead: true, &suitable)) || pick_tile(&suitable)
    return unless tile

    pokemon = build_pokemon(entry, badges, zone[:level_bonus])
    return unless charset_exists?(pokemon)

    wander_speed = @config[:wander][:speed]
    spawn = add(:pokemon, @config[:lifetime], zone: zone, pokemon: pokemon, time: tier[:time]) do |id|
      EventFactory.pokemon(id, *tile, pokemon, zone, wander_speed)
    end
    spawn.event.is_pokemon = true
    return true
  end

  # Fait apparaître une Pokéball (hors de l'eau)
  # @param balls [Hash]
  def try_spawn_ball(balls)
    tile = pick_tile { |x, y| !Game_Character::SurfTag.include?($game_map.system_tag(x, y)) }
    return unless tile

    add(:ball, balls[:lifetime]) { |id| EventFactory.ball(id, *tile, balls[:charset]) }
  end

  # Fait apparaître une orbe de Spiritomb (de nuit seulement ; elle s'en va au lever du jour)
  # @param time [Symbol, nil] moment de la journée
  def try_spawn_orb(time)
    orbs = @config[:orbs]
    return unless orbs && time == :night && count(:orb) < orbs[:max] && rand(100) < orbs[:spawn_chance]

    tile = pick_tile { |x, y| !Game_Character::SurfTag.include?($game_map.system_tag(x, y)) }
    return unless tile

    add(:orb, orbs[:lifetime], time: :night) { |id| EventFactory.orb(id, *tile, orbs[:charset]) }
  end

  # Fait apparaître le Spiritomb n'importe où (hors de l'eau) quand le joueur a assez d'orbes ; un seul à la fois
  def try_spawn_spiritomb
    config = @config[:spiritomb]
    return unless config && count(:spiritomb) == 0 && $bag.item_quantity(config[:item]) >= config[:cost]
    return unless rand(100) < config[:spawn_chance]

    tile = pick_tile { |x, y| !Game_Character::SurfTag.include?($game_map.system_tag(x, y)) }
    return unless tile

    pokemon = build_pokemon({ specie: config[:species] }, $game_variables[Yuki::Var::Badge_Count].to_i)
    return unless charset_exists?(pokemon)

    spawn = add(:spiritomb, config[:lifetime], pokemon: pokemon) { |id| EventFactory.spiritomb(id, *tile, pokemon) }
    spawn.event.is_pokemon = true
  end

  # @return [Symbol, nil] objet donné par une orbe
  def orb_item
    return @config&.dig(:orbs, :item)
  end

  # Indique si l'orbe qui vient d'être ramassée amène le joueur pile au nombre d'orbes qui fait apparaître Spiritomb
  # @return [Boolean]
  def spiritomb_threshold_reached?
    config = @config&.dig(:spiritomb)
    return false unless config

    return $bag.item_quantity(config[:item]) == config[:cost]
  end

  # @return [Symbol, nil] espèce de la rencontre Spiritomb (pour son cri)
  def spiritomb_species
    return @config&.dig(:spiritomb, :species)
  end

  # Texte du combat Spiritomb qui vient d'avoir lieu (une seule fois)
  # @return [String, nil]
  def consumed_message
    cost = @consumed_cost
    @consumed_cost = nil
    return nil unless cost

    return format(ext_text(TEXT_FILE, TEXT_SPIRITOMB_CONSUMED), count: cost)
  end

  # Crée l'event et l'ajoute à la map et au spriteset
  # @param kind [Symbol] :pokemon ou :ball
  # @param lifetime [Range] durée de vie en secondes
  # @param time [Symbol, nil] moment du tier (:day, :night)
  # @yieldparam id [Integer]
  # @yieldreturn [RPG::Event]
  # @return [Spawn]
  def add(kind, lifetime, zone: nil, pokemon: nil, time: nil)
    @next_id += 1 while @events.key?(@next_id)
    id = @next_id
    @next_id += 1
    event = Game_Event.new($game_map.map_id, yield(id))
    @events[id] = event
    $scene.spriteset&.add_event_sprite(event) if $scene.is_a?(Scene_Map)
    life = rand(lifetime) * FRAMES_PER_SECOND
    return @spawns[id] = Spawn.new(kind, event, zone, pokemon, life, :fade_in, wander_delay, time)
  end

  # Retire les éléments terminés et libérés par l'Interpreter
  def remove_done
    @spawns.values.each { |spawn| remove(spawn) if spawn.state == :done && !engaged?(spawn) }
  end

  # Retire l'event (erase : ses particules repartent) et son sprite
  # @param spawn [Spawn]
  def remove(spawn)
    event = spawn.event
    event.erase
    @events.delete(event.id) if @events[event.id].equal?(event)
    $scene.spriteset&.remove_event_sprite(event) if $scene.is_a?(Scene_Map)
    @spawns.delete(event.id)
  end

  # @param entry [Hash] { specie:, form: } tiré par Pools.pick
  # @param badges [Integer]
  # @param level_bonus [Integer] level_bonus de la zone (0 : Spiritomb)
  # @return [PFM::Pokemon] remplacé dès l'apparition en mode Randomizer, pour que le sprite et le combat concordent
  def build_pokemon(entry, badges, level_bonus = 0)
    shiny = roll_shiny
    level = rand(Pools.level_range(@config[:levels], badges, level_bonus))
    hash = { id: entry[:specie], level: level, shiny: shiny, no_shiny: !shiny }
    hash[:form] = Array(entry[:form]).sample if entry[:form]
    return PFM.game_state.randomizer.randomize_wild(PFM::Pokemon.generate_from_hash(hash))
  end

  # Vérifie le charset (sinon event invisible), signalé une fois dans le log
  # @param pokemon [PFM::Pokemon]
  # @return [Boolean]
  def charset_exists?(pokemon)
    character = pokemon.character_name
    return true if RPG::Cache.character_exist?(character)

    return false if (@missing_charsets ||= {}).key?(character)

    @missing_charsets[character] = true
    log_error("DungeonSpawns : charset « #{character} » introuvable pour #{pokemon.db_symbol} (forme #{pokemon.form}#{', shiny' if pokemon.shiny?}), apparition annulée")
    return false
  end

  # Tirage shiny au taux du donjon (ne jamais surcharger shiny_rate : shiny? la relit en direct)
  # @return [Boolean]
  def roll_shiny
    return rand < Fishing::Rewards.shiny_chance(0x10000.fdiv(@config[:shiny_rate]))
  end

  # Lance le combat contre le Pokémon de l'event
  # @param event_id [Integer]
  # @return [Boolean]
  def start_battle(event_id)
    spawn = @spawns&.[](event_id)
    return false unless spawn&.pokemon && spawn.state != :done && $scene.is_a?(Scene_Map)

    event = spawn.event
    event.opacity = 255
    event.moveto(event.x, event.y)
    event.straighten
    @battle_spawn = spawn
    consume_orbs
    $wild_battle.init_battle(spawn.pokemon)
    $scene.setup_start_battle(Battle::Scene, $wild_battle.setup(@config[:battle_id]))
    return true
  end

  # Le combat contre le Spiritomb consomme les orbes (dès son lancement : fuir ne les rend pas)
  def consume_orbs
    config = @config[:spiritomb]
    return unless config && @battle_spawn.kind == :spiritomb

    $bag.remove_item(config[:item], config[:cost])
    @consumed_cost = config[:cost]
  end

  # Retire le Pokémon à la fin de son combat, quelle que soit l'issue
  # @param logic [Battle::Logic]
  def resolve_battle(logic)
    spawn = @battle_spawn
    return unless spawn
    return unless logic.all_battlers.any? { |battler| battler && battler.bank != 0 && battler.original.equal?(spawn.pokemon) }

    @battle_spawn = nil
    finish(spawn)
  end

  # Marque une Pokéball ramassée
  # @param event_id [Integer]
  def mark_done(event_id)
    spawn = @spawns&.[](event_id)
    finish(spawn) if spawn
  end

  # Termine l'élément et l'efface tout de suite de la map. L'event reste dans $game_map.events jusqu'à remove_done
  # (command_end appelle unlock dessus), mais il ne peut plus être touché ni déclenché : sinon, à la frame où
  # l'Interpreter le libère, le joueur qui appuie vers lui relance le même combat (ou ramasse la Pokéball une 2e fois)
  # @param spawn [Spawn]
  def finish(spawn)
    spawn.state = :done
    spawn.event.erase
  end

  # Retire tout et relit la config de la map (console)
  def reset
    @spawns&.values&.each { |spawn| remove(spawn) }
    @events = nil
  end

  # Diagnostic (console : p DungeonSpawns.debug_report)
  # @return [Hash]
  def debug_report
    sync_map
    return { map_id: $game_map.map_id, configuree: false } unless @config

    x = $game_player.x
    y = $game_player.y
    zone = zone_at(x, y)
    badges = $game_variables[Yuki::Var::Badge_Count].to_i
    time = time_of_day
    return {
      map_id: $game_map.map_id,
      apparitions_actives: spawning_allowed?,
      couches: LAYERS.to_h do |layer|
        [layer, "#{count_pokemon(layer)}/#{layer_settings(layer).first} Pokémon, chance #{pity_chance(layer).round} % " \
                "(#{@pokemon_misses[layer]} s sans apparition)#{', aucune zone accessible' unless layer_reachable?(layer)}"]
      end,
      deplacement: "#{@motion.inspect} en 1 s#{' : apparitions devant' if player_moving?}",
      heure: format('%<h>02d:%<m>02d', h: $game_variables[Yuki::Var::TJN_Hour], m: $game_variables[Yuki::Var::TJN_Min]),
      moment: time || 'heure arrêtée (time: ignoré)',
      cycle_jour_nuit: DungeonDayCycle.running?,
      case_joueur: { system_tag: $game_map.system_tag(x, y), terrain_tag: $game_map.terrain_tag(x, y),
                     zone: zone && zone.values_at(:system_tag, :terrain_tag) },
      spawns: @spawns.values.map do |spawn|
        [spawn.kind, spawn.pokemon&.db_symbol, spawn.pokemon&.level, spawn.pokemon&.shiny?,
         [spawn.event.x, spawn.event.y], spawn.state, spawn.life / FRAMES_PER_SECOND, spawn.time]
      end,
      pools: @config[:zones].map do |pool_zone|
        [pool_zone.values_at(:system_tag, :terrain_tag), zone_active?(pool_zone),
         Pools.level_range(@config[:levels], badges, pool_zone[:level_bonus]),
         Pools.odds(pool_zone, badges, time).transform_values { |percent| percent.round(1) }]
      end
    }
  end
end

module DungeonSpawnsSceneMap
  def update_map_logic
    super
    DungeonSpawns.update
  end
end

Scene_Map.prepend(DungeonSpawnsSceneMap)
