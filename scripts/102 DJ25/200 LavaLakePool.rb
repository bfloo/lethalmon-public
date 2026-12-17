module LavaLakePool
  module_function
  # Définition des pools de Pokémon par nombre de badges
  # Chaque entrée correspond au pool de Pokémon possible pour un nombre donné de badges
  # Exemple : 0 badge → Pokémon de départ, 5 badges → Pokémon puissants
  POOLS = {
    0 => [:slugma, :magby, :numel, :vulpix, :darumaka, :growlithe, :pansear],
    1 => [:slugma, :magby, :numel, :vulpix, :darumaka, :growlithe, :pansear],
    2 => [:slugma, :magby, :numel, :vulpix, :darumaka, :growlithe, :simisear, :torkoal, :heatmor, :turtonator],
    3 => [:magcargo, :magmar, :camerupt, :vulpix, :darmanitan, :growlithe, :simisear, :torkoal, :heatmor, :turtonator],
    4 => [:magcargo, :magmar, :camerupt, :ninetales, :darmanitan, :arcanine, :simisear, :torkoal, :heatmor, :turtonator],
    5 => [:magcargo, :magmar, :camerupt, :ninetales, :darmanitan, :arcanine, :simisear, :torkoal, :heatmor, :turtonator]
  }


  # Tire un Pokémon aléatoire selon le nombre de badges
  def random_pokemon
    badge_count = $game_variables[988] || 0
    pool = POOLS[badge_count] || POOLS[POOLS.keys.max]
    return pool.sample 
  end
end

class Interpreter

  # Nom propre au lac de lave : un `calc_level_curve` écraserait celui du DJ20 (même classe Interpreter)
  def calc_level_curve_lava_lake
    level_curve = {
      0 => (6..8),
      1 => (14..17),
      2 => (25..27),
      3 => (35..38),
      4 => (42..44),
      5 => (48..50)
    }
    badge_count = $game_variables[988]
    rand(level_curve[badge_count] || (5..10))
  end

  def start_boss_lavalakepool
    db_symbol = LavaLakePool.random_pokemon
    level = calc_level_curve_lava_lake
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
end