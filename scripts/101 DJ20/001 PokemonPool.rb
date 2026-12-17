module PokemonPool
  module_function
  # Définition des pools de Pokémon par nombre de badges
  # Chaque entrée correspond au pool de Pokémon possible pour un nombre donné de badges
  # Exemple : 0 badge → Pokémon de départ, 5 badges → Pokémon puissants
  POOLS = {
    0 => [:abra, :eevee, :chikorita, :cleffa, :slakoth, :spoink, :mime_jr, :riolu, :fennekin, :scatterbug, :espurr, :impidimp, :milcery], # 4 a 7
    1 => [:abra, :eevee, :chikorita, :cleffa, :slakoth, :spoink, :mime_jr, :riolu, :fennekin, :spewpa, :espurr, :impidimp, :milcery], # 12 a 16
    2 => [:kadabra, :eevee, :bayleef, :clefairy, :vigoroth, :spoink, :mime_jr, :riolu, :braixen, :vivillon, :espurr, :impidimp, :milcery, :hawlucha], # 23 a 27
    3 => [:kadabra, :eevee, :bayleef, :clefairy, :vigoroth, :grumpig, :mr_mime, :riolu, :braixen, :vivillon, :meowstic, :morgrem, :alcremie, :hawlucha, :togedemaru], # 34 a 36
    4 => [:kadabra, :eevee, :meganium, :clefable, :slaking, :grumpig, :mr_mime, :lucario, :delphox, :vivillon, :meowstic, :grimmsnarl, :alcremie, :hawlucha, :togedemaru], #41 à 43
    5 => [:alakazam, :eevee, :meganium, :clefable, :slaking, :grumpig, :mr_mime, :lucario, :delphox, :vivillon, :meowstic, :grimmsnarl, :alcremie, :hawlucha, :togedemaru] #47 à 50
  }


  # Tire un Pokémon aléatoire selon le nombre de badges
  def random_pokemon
    badge_count = $game_variables[988] || 0
    pool = POOLS[badge_count] || POOLS[POOLS.keys.max]
    return pool.sample 
  end
end

class Interpreter

  def calc_level_curve
    level_curve = {
      0 => (4..7),
      1 => (12..16),
      2 => (23..27),
      3 => (34..36),
      4 => (41..43),
      5 => (47..50)
    }
    badge_count = $game_variables[988]
    rand(level_curve[badge_count] || (5..10))
  end
  def start_wild_pokemonpool
    db_symbol = PokemonPool.random_pokemon
    level = calc_level_curve
    pokemon = PFM::Pokemon.generate_from_hash(id: db_symbol, level: level)
    call_battle_wild(pokemon, nil)
  end

  def start_boss_pokemonpool
    db_symbol = PokemonPool.random_pokemon
    level = calc_level_curve
    badge_count = $game_variables[988]

    # Calcule du nbr de bar d'hp par rapport aux nombres de badges (2 / 2 / 3 / 3 / 4 / 5)
    nbr_bar_hp = if badge_count >= 5
      5
    else
      ((badge_count - 1) / 2.0).ceil + 2
    end

    pokemon = PFM::Pokemon.generate_from_hash(id: db_symbol, level: level, boss: true, nb_bars_hp: nbr_bar_hp)
    call_battle_boss(pokemon)
  end

  def moody_fight
    db_symbol = PokemonPool.random_pokemon
    level = calc_level_curve
    level += 4
    pokemon = PFM::Pokemon.generate_from_hash(id: db_symbol, level: level)
    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_id = 42
    party = []
    party << pokemon
    bi.add_party(1, party, nil, nil, nil, nil, nil, 3)
    $scene.call_scene(Battle::Scene, bi)
  end
end