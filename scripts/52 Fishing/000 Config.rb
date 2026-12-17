module Fishing
  # Objet requis pour pêcher
  ROD_ITEM = :canne
  # Fichier de textes (Data/Text/Dialogs/51.csv)
  TEXT_FILE = 51
  # « On dirait qu'on peut pêcher depuis cet endroit. »
  TEXT_SPOT = 0
  # « Sortir la canne à pêche ? »
  TEXT_ASK = 1
  # « Un Pokémon a mordu à l'hameçon ! »
  TEXT_BITE = 2
  # « Prise parfaite ! »
  TEXT_PERFECT = 3
  # « Sortir la canne à pêche ? (%<steps>d pas) »
  TEXT_ASK_WITH_STEPS = 45
  # « Les Pokémon du coin se sont enfuis… »
  TEXT_SPOT_FLED = 46
  # « Sortir la canne à pêche ? (%<time>s d'exploration) » (timer de donjon)
  TEXT_ASK_WITH_TIME = 47
  # « Le Pokémon s'est enfuit ! » (fichier, ligne)
  ESCAPED_TEXT = [1, 0]
  # Affiche aussi TEXT_SPOT quand le joueur a la canne
  SHOW_SPOT_TEXT_WITH_ROD = false
  # Affiche TEXT_BITE avant le minijeu
  SHOW_BITE_TEXT = true

  # Common event du combat sauvage
  WILD_BATTLE_COMMON_EVENT = 1
  # Transition de combat (7 = HGSSSeaWild), la valeur précédente est restaurée
  BATTLE_TRANSITION = 7
  # Switches de palier de badges (index = nombre de badges)
  BADGE_SWITCHES = [975, 974, 973, 972, 971, 970, 969, 968, 967]

  # Frames d'attente avant la touche
  BITE_DELAY = (120..360)
  # Frames pour ferrer après le « ! » (nil = ferrage automatique)
  REACTION_FRAMES = 70
  # Frames d'animation de la canne
  ROD_ANIMATION_FRAMES = 20
  # Pas de donjon coûtés par une pêche où un Pokémon a été ferré
  STEP_COST = 25
  # Chance (en %) que le spot disparaisse après une pêche où un Pokémon a été ferré.
  # Effacement façon « Erase Event » : le spot revient en rechargeant la map.
  SPOT_FLEE_CHANCE = 50
  # Le clic gauche compte comme A
  MOUSE_ENABLED = true

  # Sons (nil = muet)
  BITE_SE = 'audio/se/126-water01'
  HOOK_SE = 'audio/se/F-Rod Reel'
  BOUNCE_SE = nil
  CATCH_SE = 'audio/se/055-right01'
  ESCAPE_SE = 'audio/se/057-wrong01'
  SHINY_SE = 'audio/se/se_shiny'
  PERFECT_ME = 'audio/me/PerfectCatch'

  # Difficulté ajoutée à une proie shiny
  SHINY_DIFFICULTY_BONUS = 12
  # Ligne de fish.png d'une proie shiny
  SHINY_LOOK = 4
  # IV forcées à 31 après une prise parfaite
  PERFECT_IVS = 3
  # Multiplicateur de la seconde chance shiny d'une prise parfaite
  PERFECT_SHINY_MULTIPLIER = 4

  # Réglages du minijeu, en unités de la colonne (hauteur 568)
  MINIGAME = {
    bar_height: 112,
    lift: -0.9,
    gravity: 0.7,
    drag: 0.88,
    max_speed: 8.0,
    reverse_boost: 2.0,
    bounce: 0.2,
    in_zone_damping: 1.0,
    fish_start: (0.2..0.55),
    progress_start: 0.3,
    progress_gain: 0.0026,
    progress_loss: 0.003,
    intro_frames: 40,
    outro_frames: 40,
    perfect_outro_frames: 80
  }

  # Améliorations de l'atelier, dans l'ordre de navigation.
  # Effets : grip step_reduction, reel bar_bonus, line loss_multiplier, bait rare_bonus
  UPGRADES = {
    grip: {
      name: 32,
      slot: [16, 92],
      anchor: [70, 160],
      levels: [
        { name: 39, description: 42, price: 750, step_reduction: 5 },
        { name: 40, description: 43, price: 1000, step_reduction: 10 },
        { name: 41, description: 44, price: 1500, step_reduction: 15 }
      ]
    },
    reel: {
      name: 16,
      slot: [16, 164],
      anchor: [100, 152],
      levels: [
        { name: 18, description: 21, price: 1000, bar_bonus: 12 },
        { name: 19, description: 22, price: 1250, bar_bonus: 24 },
        { name: 20, description: 23, price: 2000, bar_bonus: 40 }
      ]
    },
    line: {
      name: 31,
      slot: [276, 64],
      anchor: [244, 96],
      levels: [
        { name: 33, description: 36, price: 500, loss_multiplier: 0.9 },
        { name: 34, description: 37, price: 850, loss_multiplier: 0.8 },
        { name: 35, description: 38, price: 1750, loss_multiplier: 0.6 }
      ]
    },
    bait: {
      name: 17,
      slot: [276, 150],
      anchor: [244, 126],
      levels: [
        { name: 24, description: 27, price: 1000, rare_bonus: 1.0 },
        { name: 25, description: 28, price: 1500, rare_bonus: 1.8 },
        { name: 26, description: 29, price: 2500, rare_bonus: 2.4 }
      ]
    }
  }

  # Pools de pêche : paliers du plus commun au plus rare.
  # Options d'un pool : require_rod, battle, consume_spot, step_cost, flee_chance, shiny, success_text, fail_text
  #
  # Rencontres d'un palier (détail des options dans 007 Encounters.rb) :
  #   levels:  niveaux par nombre de badges (index 0 = 0 badge ; au-delà, la dernière valeur sert)
  #   species: [:specie, options], ex. [:poliwag, 3 => :poliwhirl, 5 => :poliwrath], [:slowpoke, form: 1],
  #            [:slowpoke, form: [0, 1]], [:politoed, from: 5], [:magikarp, 3 => nil], [:x, levels: { 1 => 10..12 }]
  #   groups:  (ancien format) ID de groupes Studio par nombre de badges, prioritaire sur levels/species
  POOLS = {
    # Ex handle_battle_group_a (Map026, Map031), ex groupes Studio 24-29, 151-156, 295-300, 413-418, 705-716
    a: {
      tiers: [
        # Magicarpe
        { weight: 26, difficulty: 30, motion: :mixed, look: 0,
          levels: [4..6, 8..12, 16..18, 24..26, 33..36, 43..45],
          species: [
            [:magikarp]
          ] },
        # Magicarpe, Barloche
        { weight: 22, difficulty: 42, motion: :mixed, look: 0,
          levels: [4..6, 8..12, 16..18, 30..32, 40..42, 46..48],
          species: [
            [:magikarp, levels: { 1 => 10..12 }],
            [:barboach]
          ] },
        # Axoloto/Maraiste, Poissirène/Poissoroy, Barloche/Barbicha
        { weight: 18, difficulty: 55, motion: :sinker, look: 1,
          levels: [4..6, 8..12, 18..20, 33..34, 42..44, 47..48],
          species: [
            [:wooper, 2 => :quagsire, levels: { 2 => 20..20 }],
            [:goldeen, 4 => :seaking],
            [:barboach, 4 => :whiscash]
          ] },
        # Ptitard, Marill, Amonita (+ Tarpaud à 5 badges)
        { weight: 15, difficulty: 68, motion: :mixed, look: 1,
          levels: [4..6, 8..12, 18..21, 34..36, 44..46, 48..50],
          species: [
            [:poliwag, 3 => :poliwhirl, 5 => :poliwrath],
            [:marill, 3 => :azumarill],
            [:omanyte, 4 => :omastar, levels: { 2 => 21..21 }],
            [:politoed, from: 5]
          ] },
        # Ramoloss, Corayon, Ptitard
        { weight: 12, difficulty: 78, motion: :floater, look: 2,
          levels: [4..6, 8..12, 20..22, 37..39, 46..48, 52..53],
          species: [
            [:slowpoke, 3 => :slowbro],
            [:corsola],
            [:poliwag, 3 => :poliwhirl, 4 => :poliwrath]
          ] },
        # Kokiyas, Corayon (+ Tortank à partir de 3 badges)
        { weight: 7, difficulty: 86, motion: :dart, look: 3,
          levels: [4..6, 8..12, 20..22, 40..40, 47..49, 52..53],
          species: [
            [:shellder, 3 => :cloyster],
            [:corsola, levels: { 2 => 22..22 }],
            [:blastoise, from: 3]
          ] }
      ]
    },
    # Ex handle_battle_group_b (Map084), ex groupes Studio 514-525, 717-722
    b: {
      tiers: [
        { weight: 50, difficulty: 35, motion: :mixed, look: 0,
          levels: [5..7, 13..15, 22..25, 34..36, 44..46, 52..53],
          species: [
            [:magikarp, 3 => nil],
            [:krabby, 3 => :kingler],
            [:finneon, 3 => :lumineon],
            [:feebas, 5 => :milotic],
            [:clamperl, 4 => :huntail],
            [:seel, 3 => :dewgong],
            [:goldeen, 3 => :seaking],
            [:tympole, 3 => :palpitoad, 4 => :seismitoad],
            [:lotad, 2 => :lombre, 5 => :ludicolo],
            [:gorebyss, from: 4]
          ] },
        { weight: 33, difficulty: 62, motion: :mixed, look: 1,
          levels: [6..8, 14..16, 23..25, 34..36, 44..46, 54..55],
          species: [
            [:clauncher, 4 => :clawitzer],
            [:arrokuda, 3 => :barraskewda],
            [:tentacool, 3 => :tentacruel],
            [:wimpod, 3 => :golisopod],
            [:chinchou, 3 => :lanturn],
            [:bidoof, 3 => :bibarel]
          ] },
        { weight: 17, difficulty: 82, motion: :dart, look: 3,
          levels: [7..10, 14..17, 24..27, 35..38, 45..47, 55..57],
          species: [
            [:staryu, 3 => :starmie],
            [:totodile, 2 => :croconaw, 3 => :feraligatr, levels: { 3 => 36..38 }],
            [:horsea, 4 => :seadra, 5 => :kingdra],
            [:slowpoke, 3 => :slowbro],
            [:slowpoke, form: 1, 3 => :slowbro],
            [:shellder, 4 => :cloyster],
            [:buizel, 3 => :floatzel],
            [:popplio, 2 => :brionne, 3 => :primarina, levels: { 3 => 36..38 }],
            [:skrelp, 3 => :dragalge, levels: { 3 => 36..38 }],
            [:slowking, from: 3],
            [:slowking, form: 1, from: 3],
            [:gyarados, from: 3]
          ] }
      ]
    },
    c: {
      tiers: [
        { weight: 40, difficulty: 31, motion: :mixed, look: 0,
          levels: [5..7, 13..15, 21..23, 29..31, 37..39, 45..47],
          species: [
            [:magikarp, 3 => :gyarados],
            [:tentacool, 4 => :tentacruel],
            [:lotad, 2 => :lombre, 5 => :ludicolo]
          ] },
        { weight: 25, difficulty: 50, motion: :mixed, look: 1,
          levels: [5..7, 13..15, 21..23, 29..31, 37..39, 45..47],
          species: [
            [:dewpider, 3 => :araquanid],
            [:azurill, 1 => :marill, 3 => :azumarill],
            [:skrelp, 5 => :dragalge],
            [:qwilfish, form: 1, 4 => [:overqwil, 0]]
          ] },
        { weight: 10, difficulty: 84, motion: :mixed, look: 3,
          levels: [5..7, 13..15, 21..23, 29..31, 37..39, 45..47],
          species: [
            [:wimpod, 4 => :golisopod],
            [:popplio, 2 => :brionne, 4 => :primarina],
            [:bruxish, from: 1]
          ] }
      ]
    },
    # Spot d'entraînement (Map065)
    tutorial: {
      require_rod: false,
      battle: false,
      step_cost: 0,
      flee_chance: 0,
      shiny: false,
      success_text: [50, 27],
      fail_text: [50, 28],
      tiers: [
        { weight: 1, difficulty: 30, motion: :mixed, look: 0 }
      ]
    }
  }

  module_function

  # @param name [Symbol]
  # @return [Hash, nil]
  def pool(name)
    return POOLS[name.to_sym]
  end

  # Tire un palier selon les poids (appât équipé compris)
  # @param pool [Hash]
  # @param rng [Random]
  # @return [Hash]
  def roll_tier(pool, rng = Random)
    tiers = pool[:tiers]
    weights = Upgrades.tier_weights(tiers)
    roll = rng.rand * weights.sum
    return tiers[weights.index { |weight| (roll -= weight) < 0 } || -1]
  end

  # Nombre de badges d'après le switch de palier actif
  # @return [Integer]
  def badge_index
    index = BADGE_SWITCHES.index { |switch_id| $game_switches[switch_id] }
    return index || $game_variables[Yuki::Var::Badge_Count].to_i
  end

  # Les pas de donjon sont-ils comptés ? (mêmes gardes que PFM::GameState#apply_dungeon_step)
  # @return [Boolean]
  def dungeon_steps_active?
    return true if DungeonTimer.active?

    return !PFM.game_state.is_dungeon_finished && !$game_switches[977]
  end

  # Groupe Studio d'un palier en ancien format (groups:) pour les badges courants
  # @param tier [Hash]
  # @return [Integer, nil]
  def group_id(tier)
    groups = tier[:groups]
    return nil if groups.nil? || groups.empty?

    return groups[badge_index.clamp(0, groups.size - 1)]
  end

  # @param path [String, nil]
  def play_se(path)
    Audio.se_play(path) if path
  end

  # Coupe les SE en cours et, si demandé, le jingle (ce qui rend aussi la main à la musique)
  # @param me [Boolean]
  def stop_sounds(me: false)
    Audio.se_stop
    Audio.me_stop if me
  end

  # Minijeu affiché par le spriteset de la map
  # @return [Fishing::Minigame, nil]
  def current_minigame
    return $game_temp&.fishing_minigame
  end

  # @param minigame [Fishing::Minigame, nil]
  def current_minigame=(minigame)
    $game_temp.fishing_minigame = minigame
  end
end

# Stocké dans Game_Temp pour disparaître avec lui (soft reset, chargement de partie)
class Game_Temp
  # @return [Fishing::Minigame, nil]
  attr_accessor :fishing_minigame
end
