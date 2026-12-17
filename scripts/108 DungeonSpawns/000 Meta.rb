# Pokémon et Pokéballs créés à la volée autour du joueur (doc : README.md de ce dossier)
module DungeonSpawns
  # Réglages par défaut d'une map
  DEFAULTS = {
    spawn_radius: 8,
    min_distance: 3,
    min_spacing: 2,
    player_zone_weight: 3,
    despawn_radius: 14,
    max_pokemon: 6,
    spawn_chance: 20,
    water: { max: 3, spawn_chance: 20 },
    lifetime: 40..70,
    fade_frames: 30,
    levels: [5..7, 14..16, 22..24, 34..37, 42..45, 49..51], # médiane des groupes Studio, = SlidePokemon::DEFAULT_LEVELS
    battle_id: 1,
    shiny_rate: 256,
    shiny_se: 'shiny_se_arceus',
    require_timer: true,
    wander: { frequency: 3, speed: 2 },
    balls: { max: 2, spawn_chance: 5, lifetime: 90..150, charset: 'fx-Pokeball' },
    orbs: nil,
    spiritomb: nil,
    day_cycle: nil,
    zones: []
  }
  # Réglages par défaut des orbes de Spiritomb (nuit seulement ; item : objet gagné au ramassage)
  ORBS_DEFAULTS = { max: 1, spawn_chance: 10, lifetime: 40..70, charset: 'fx-spiritomb-orb', item: :spiritomb_orb }
  # Réglages par défaut de la rencontre Spiritomb (cost : orbes consommées au combat, spawn_chance : % par seconde
  # tant que le joueur a assez d'orbes et qu'aucun Spiritomb n'est présent)
  SPIRITOMB_DEFAULTS = { species: :spiritomb, item: :spiritomb_orb, cost: 10, spawn_chance: 15, lifetime: 60..90 }
  # Réglages par défaut du cycle jour/nuit accéléré (day_length : secondes réelles pour 24 h de jeu)
  DAY_CYCLE_DEFAULTS = { start_hour: 12, start_minute: 0, day_length: 180 }
  # Moments d'un tier (time:) => valeurs de $game_variables[Yuki::Var::TJN_Tone] (0 nuit, 1 soir, 2 matin, 3 jour)
  TIMES = { day: [2, 3], night: [0, 1] }
  # Réglages par défaut d'une zone (level_bonus : ajouté aux niveaux de levels sur cette zone)
  ZONE_DEFAULTS = { terrain_tag: nil, requires_item: nil, surf: false, shadow: true, level_bonus: 0, tiers: [] }
  # SystemTags d'eau (Pass Surf requis, event en état surf, sans ombre ; Pokémon comptés à part, cf. water:)
  WATER_TAGS = %i[TPond TSea]
  # Objet requis par défaut sur une zone d'eau
  SURF_ITEM = :pass_surf
  # Premier id des events créés
  FIRST_EVENT_ID = 50_000
  # Nom des events créés
  EVENT_NAME = 'DJSpawn'
  # Cases tirées à chaque tentative d'apparition
  SPAWN_ATTEMPTS = 16
  # Pity des Pokémon : chaque seconde ratée augmente la chance (depuis spawn_chance), qui atteint 100 %
  # à la PITY_SECONDS-ième seconde (≥ 2), donc au moins une apparition toutes les PITY_SECONDS s sous le maximum
  PITY_SECONDS = 3
  # Cases parcourues en 1 s à partir desquelles le joueur est « en mouvement » (apparitions devant lui)
  MOVING_TILES = 2
  # En mouvement : une apparition de rattrapage par seconde par tranche de N places libres
  CATCH_UP_SLOTS = 2
  # Largeur (en cases) de la bande d'apparition juste après le bord de l'écran, devant le joueur
  AHEAD_BAND = 4
  # Demi-largeur du couloir devant le joueur où rien n'apparaît en mouvement (combats imposés en plein sprint)
  PATH_CORRIDOR = 1
  # Écart minimal entre une apparition devant le joueur et le rayon de disparition
  DESPAWN_MARGIN = 2
  # Frames par seconde
  FRAMES_PER_SECOND = 60
  # Call Script de l'event Pokémon
  POKEMON_SCRIPT = 'dungeon_spawn_battle'
  # Call Scripts de l'event Pokéball (no_delete : l'event n'existe pas dans RMXP)
  BALL_SCRIPTS = ['pick_item_randomized($game_variables[988], nil, nil, true)', 'dungeon_spawn_collected']
  # Call Script de l'event orbe (item ramassé, puis retrait de l'event)
  ORB_SCRIPT = 'dungeon_spawn_orb'
  # Call Scripts de l'event Spiritomb (combat, puis message de consommation des orbes au retour sur la map)
  SPIRITOMB_SCRIPTS = [POKEMON_SCRIPT, 'dungeon_spawn_consumed']
  # Fichier de texte et ligne du message « Spiritomb a consommé N flammes » (Data/Text/Dialogs/51.csv, param : count)
  TEXT_FILE = 51
  TEXT_SPIRITOMB_CONSUMED = 48
  # Ligne du message « les flammes ont attiré un esprit malveillant » (quand le joueur atteint le coût en orbes)
  TEXT_SPIRITOMB_ATTRACTED = 75

  # Configs enregistrées, par id de map
  REGISTRY = {}

  # Enregistre la config d'une map
  # @param map_id [Integer, Array<Integer>]
  # @param config [Hash] cf. DEFAULTS
  def self.register(map_id:, **config)
    config = DEFAULTS.merge(config)
    config[:wander] = DEFAULTS[:wander].merge(config[:wander])
    config[:water] = DEFAULTS[:water].merge(config[:water] || {})
    config[:balls] &&= DEFAULTS[:balls].merge(config[:balls])
    config[:orbs] &&= ORBS_DEFAULTS.merge(config[:orbs])
    config[:spiritomb] &&= SPIRITOMB_DEFAULTS.merge(config[:spiritomb])
    config[:day_cycle] &&= DAY_CYCLE_DEFAULTS.merge(config[:day_cycle])
    config[:zones] = config[:zones].map { |zone| zone_with_defaults(zone) }
    Array(map_id).each { |id| REGISTRY[id] = config }
  end

  # @param zone [Hash]
  # @return [Hash]
  def self.zone_with_defaults(zone)
    defaults = ZONE_DEFAULTS
    defaults = defaults.merge(requires_item: SURF_ITEM, surf: true, shadow: false) if WATER_TAGS.include?(zone[:system_tag])
    return defaults.merge(zone)
  end
end
