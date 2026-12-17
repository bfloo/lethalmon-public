module PhenomPool
  module_function
  # Définition des pools de Pokémon par nombre de badges
  # Chaque entrée correspond au pool de Pokémon possible pour un nombre donné de badges
  # Exemple : 0 badge → Pokémon de départ, 5 badges → Pokémon puissants
  POOL_DUST = {
    0 => [:shieldon, :golett, :cufant, :bronzor, :larvitar, :scorbunny, :geodude, :rockruff],
    1 => [:shieldon, :golett, :cufant, :bronzor, :larvitar, :scorbunny, :geodude, :rockruff],
    2 => [:shieldon, :golett, :cufant, :bronzor, :larvitar, :raboot, :graveler, :rockruff, :turtonator, :klefki, :audino, :morpeko],
    3 => [:bastiodon, :golett, :cufant, :bronzong, :pupitar, :raboot, :graveler, :rockruff, :turtonator, :klefki, :audino, :morpeko],
    4 => [:bastiodon, :golett, :copperajah, :bronzong, :pupitar, :cinderace, :graveler, :rockruff, :turtonator, :klefki, :audino, :morpeko],
    5 => [:bastiodon, :golurk, :copperajah, :bronzong, :pupitar, :cinderace, :golem, :rockruff, :turtonator, :klefki, :audino, :morpeko]
  }

  POOL_BRIDGE = {
    0 => [:archen, :hoothoot, :pidgey, :fletchling, :oricorio, :rookidee],
    1 => [:archen, :noctowl, :pidgey, :fletchling, :oricorio, :rookidee, :tropius, :chatot, :minior],
    2 => [:hawlucha, :aerodactyl, :skarmory, :archen, :noctowl, :pidgeotto, :fletchinder, :oricorio, :corvisquire, :tropius, :chatot, :minior],
    3 => [:hawlucha, :aerodactyl, :skarmory, :archeops, :noctowl, :pidgeotto, :fletchinder, :oricorio, :corvisquire, :tropius, :chatot, :minior],
    4 => [:hawlucha, :aerodactyl, :skarmory, :archeops, :noctowl, :pidgeot, :talonflame, :oricorio, :corviknight, :tropius, :chatot, :minior],
    5 => [:hawlucha, :aerodactyl, :skarmory, :archeops, :pidgeot, :talonflame, :oricorio, :corviknight, :tropius, :chatot, :minior]
  }

  # Tire un Pokémon aléatoire dans le pool fourni selon le nombre de badges
  # @param pool [Hash] POOL_DUST ou POOL_BRIDGE
  def random_pokemon(pool)
    badge_count = $game_variables[988] || 0
    pokemons = pool[badge_count] || pool[pool.keys.max]
    return pokemons.sample
  end
end

class Interpreter
  # Courbe de niveau du pool DUST.
  # Le pool dust se joue sur plusieurs terrain_tag : les niveaux moyens des Pokémon
  # dépendent donc du terrain_tag où se trouve le joueur.
  # Structure : terrain_tag (0 à 4) => { nombre de badges (0 à 5) => plage de niveaux }
  DUST_LEVEL_CURVE = {
    0 => { 0 => (4..5), 1 => (11..12), 2 => (21..22), 3 => (28..29), 4 => (35..37), 5 => (46..48) },
    1 => { 0 => (5..7), 1 => (14..16), 2 => (24..25), 3 => (33..35), 4 => (40..42), 5 => (46..48) },
    2 => { 0 => (4..8), 1 => (16..18), 2 => (25..27), 3 => (35..37), 4 => (42..44), 5 => (49..50) },
    3 => { 0 => (6..8), 1 => (16..19), 2 => (26..28), 3 => (36..38), 4 => (43..45), 5 => (49..52) },
    4 => { 0 => (7..9), 1 => (17..19), 2 => (27..29), 3 => (36..38), 4 => (45..46), 5 => (51..53) }
  }

  # Courbe de niveau du pool BRIDGE.
  # Le pool bridge ne se joue que sur un seul terrain_tag : la courbe ne dépend donc
  # que du nombre de badges.
  # Structure : nombre de badges (0 à 5) => plage de niveaux
  BRIDGE_LEVEL_CURVE = {
    0 => (8..9),
    1 => (18..20),
    2 => (27..28),
    3 => (35..37),
    4 => (43..45),
    5 => (50..53)
  }

  # Calcule le niveau d'un Pokémon du pool DUST en fonction du terrain_tag du joueur et du nombre de badges
  def calc_level_curve_dust
    terrain_tag = $game_player.terrain_tag
    badge_count = $game_variables[988]
    curve = DUST_LEVEL_CURVE[terrain_tag] || DUST_LEVEL_CURVE[0]
    rand(curve[badge_count] || (5..10))
  end

  # Calcule le niveau d'un Pokémon du pool BRIDGE en fonction du nombre de badges
  def calc_level_curve_bridge
    badge_count = $game_variables[988]
    rand(BRIDGE_LEVEL_CURVE[badge_count] || (5..10))
  end

  # Lance un combat sauvage à partir d'un pool de phénomène
  # @param pool_type [Symbol] :dust ou :bridge
  def start_wild_phenompool(pool_type)
    case pool_type
    when :dust
      pool = PhenomPool::POOL_DUST
      level = calc_level_curve_dust
    when :bridge
      pool = PhenomPool::POOL_BRIDGE
      level = calc_level_curve_bridge
    else
      raise ArgumentError, "Pool de phénomène inconnu : #{pool_type.inspect}"
    end

    db_symbol = PhenomPool.random_pokemon(pool)
    pokemon = PFM::Pokemon.generate_from_hash(id: db_symbol, level: level)
    call_battle_wild(pokemon, nil)
  end
end
