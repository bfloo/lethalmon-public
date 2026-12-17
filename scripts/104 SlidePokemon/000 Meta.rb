# Pokémon sauvages et objets au sol qui apparaissent sur les tuiles d'un SystemTag donné
# (pensé pour les zones de glissade DJ26_Slide). Le joueur rentre dans les Pokémon en glissant :
# l'event bloque la case, déclenche le combat au contact, puis libère la case et la glissade
# repart. Les objets, eux, sont traversables et se ramassent au passage, sans interrompre la
# descente : un bandeau s'affiche en haut de l'écran à la place du message classique.
#
# Tous les slots — Pokémon comme objets — partagent le même tirage de case et le même écart
# minimal : rien n'apparaît jamais collé à autre chose.
#
# ── Enregistrement (cf. 100 Pool DJ26.rb) ────────────────────────────────────
#   SlidePokemon.register(
#     map_id: 117,              # Integer ou Array<Integer>
#     system_tag: :DJ26_Slide,  # Symbol (résolu au runtime) ou Integer
#     terrain_tag: 1,           # optionnel, nil = n'importe quel terrain_tag
#     pool: { 0 => [:espece, [:espece_a_forme, form], ...], 1 => [...] }, # indexé par nombre de
#                                # badges (clampé) ; une entrée [Symbol, Integer] cible une forme
#                                # précise, ex: [:yamask, 1] pour Yamask Galar
#     respawn_delay: 600,       # optionnel, frames avant réapparition d'un slot vidé
#     min_spawn_distance: 10,   # optionnel, distance mini (en tuiles) avec le joueur
#     min_spawn_spacing: 2,     # optionnel, écart mini entre deux slots (2 = pas de case adjacente)
#     levels: [5..7, 14..16],   # optionnel, niveaux par nombre de badges (au-delà, la dernière plage sert)
#     level_progress: { steps: 400, start: -2, end: 2 }, # optionnel, décalage des niveaux : start à 0 pas
#                                # dans le donjon, end à steps pas ou plus (interpolé entre les deux)
#     battle_id: 1,             # optionnel
#     steps_per_encounter: 5,   # optionnel, pas de donjon coûtés par une rencontre (0 = aucun)
#     steps_per_loop: 20,       # optionnel, pas coûtés par un bouclage de pente (0 = aucun)
#     pickup_se: 'audio/se/menu_get', # optionnel, son de ramassage (nil = muet)
#     pickup: {                 # optionnel, la pokéball au sol
#       steps_chance: 10,       # % de chance de tomber sur des pas plutôt qu'un objet
#       type_override: nil,     # force une catégorie d'ItemRandomizer (ex: :pokeball_3)
#       quantity_probs: nil,    # surcharge les probabilités de quantité
#       steps_variable_id: 996, # variable incrémentée par le tirage "pas"
#       steps_count: 30,
#       steps_label: nil,       # %d est remplacé par steps_count ; nil = ext_text(9000, 173)
#       item_steps_cost: 0      # pas de donjon facturés quand la pokéball donne un objet (0 = aucun,
#                                # jamais facturé quand elle donne des pas)
#     }
#   )
#
# ── Setup côté RMXP ─────────────────────────────────────────────────────────
# 1. Un event "slot" par élément simultané souhaité (le nombre d'events placés EST le nombre
#    d'éléments présents en même temps), avec un Call Script qui détermine son type :
#
#    Pokémon — `interact_slide_pokemon`
#      - Trigger : Event Touch
#      - Through : décoché (l'event doit bloquer le joueur)
#
#    Pokéball au sol — `pickup_slide_ball`
#      - Trigger : Player Touch
#      - Through : COCHÉ (la pokéball se ramasse au passage, sans bloquer)
#
#    Le graphic de l'event n'a aucune importance : il est remplacé au spawn.
#
#    Note : pendant une glissade, PSDK n'évalue pas les triggers Player Touch
#    (update_check_trigger est sauté tant que @sliding est vrai). Le ramassage en pleine descente
#    est donc détecté par le parallel process ; le Call Script ne sert qu'aux ramassages effectués
#    en marchant normalement, et sert surtout de marqueur de type pour le scan de la map.
#
# 2. Un Parallel Process (event de map ou common event) appelant
#    `update_slide_pokemon` chaque frame.
#
# ── Bouclage de pente ───────────────────────────────────────────────────────
# Quand on téléporte le joueur du bas de la pente vers le haut, appeler
# `reset_existing_pokemon` APRÈS le Transfer Player : les slots manqués sont
# retirés et retirés au sort plus bas, pour une glissade qui paraît continue.
#
# La descente elle-même ne coûte aucun pas de donjon (PSDK ne les compte pas pendant une
# glissade), on peut donc facturer le tour de pente ici : `reset_existing_pokemon(20)` ajoute
# 20 pas, ou rien si on ne passe pas d'argument et que steps_per_loop n'est pas configuré.
#
# Aucun état n'est sauvegardé : positions, espèces et niveaux sont retirés à
# chaque chargement de la map, donc le système se réutilise tel quel à chaque
# retour sur la planète.
module SlidePokemon
  # @return [Integer] frames avant qu'un slot vidé ne fasse réapparaître un Pokémon
  DEFAULT_RESPAWN_DELAY = 600
  # @return [Integer] frames avant nouvelle tentative quand aucune case valide n'est libre
  RETRY_SPAWN_DELAY = 30
  # @return [Integer] distance (en tuiles) minimale entre le joueur et un spawn
  DEFAULT_MIN_SPAWN_DISTANCE = 10
  # @return [Integer] écart minimal entre deux Pokémon posés, en tuiles.
  #   2 = aucun Pokémon sur une des 8 cases adjacentes, 3 = une case de vide en plus, etc.
  DEFAULT_MIN_SPAWN_SPACING = 2
  # @return [Integer] battle_id utilisé par défaut
  DEFAULT_BATTLE_ID = 1
  # @return [Integer] pas de donjon coûtés par une rencontre
  DEFAULT_STEPS_PER_ENCOUNTER = 5
  # @return [Array<Range>] niveaux par nombre de badges : médiane des groupes Studio des donjons
  #   (même courbe que DungeonSpawns::DEFAULTS[:levels])
  DEFAULT_LEVELS = [5..7, 14..16, 22..24, 34..37, 42..45, 49..51]
  # @return [Hash] décalage des niveaux selon les pas faits dans le donjon (start à 0 pas, end à steps pas ou plus)
  DEFAULT_LEVEL_PROGRESS = { steps: 400, start: 0, end: 0 }
  # @return [Integer] niveau plancher d'un Pokémon
  MIN_LEVEL = 1
  # @return [Integer] niveau plafond d'un Pokémon
  MAX_LEVEL = 100
  # @return [Array<Integer>] coordonnées hors map où sont parqués les slots inutilisés
  PARKING_POSITION = [-10, -10]
  # @return [Array<Integer>] codes RMXP d'un Call Script (première ligne / lignes suivantes)
  SCRIPT_COMMAND_CODES = [355, 655]
  # @return [Hash{String => Symbol}] Script Call identifiant un event slot => type de slot
  SLOT_SCRIPT_CALLS = {
    'interact_slide_pokemon' => :pokemon,
    'pickup_slide_ball' => :pickup
  }
  # @return [String] son joué au ramassage (nil pour aucun)
  DEFAULT_PICKUP_SE = 'audio/se/menu_get'
  # @return [String] charset de la pokéball au sol
  PICKUP_CHARSET = 'fx-Pokeball'
  # @return [Hash] config par défaut de la pokéball au sol.
  #   Une seule pokéball, dont le contenu est tiré au ramassage : steps_chance % du temps des pas
  #   d'exploration, sinon un objet aléatoire d'ItemRandomizer.
  #   steps_variable_id 996 = budget de pas du donjon, celui que consomme le compteur d'exploration.
  #   steps_label absent : give_steps_reward retombe sur ext_text(9000, 173), traduit et résolu à
  #   l'affichage (donc dans la langue courante), plutôt qu'un texte figé en français ici.
  DEFAULT_PICKUP_CONFIG = {
    charset: PICKUP_CHARSET,
    steps_chance: 10,
    type_override: nil,
    quantity_probs: nil,
    steps_variable_id: 996,
    steps_count: 30,
    steps_label: nil,
    item_steps_cost: 0
  }

  # Registre des zones de spawn.
  META = { SLIDE_POKEMON: [] }

  # Enregistre une zone de spawn.
  # À appeler depuis un fichier chargé après 000 Meta.rb.
  #
  # @param entry [Hash] configuration (cf. en-tête du fichier)
  # @return [void]
  def self.register(**entry)
    META[:SLIDE_POKEMON] << entry
  end
end
