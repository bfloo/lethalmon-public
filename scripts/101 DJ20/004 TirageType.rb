class Interpreter
  TEXT_TYPE = {
    poison:   12,
    fire:     0,
    electric: 3,
    fairy:    16,
    rock:     13,
    ghost:    8
  }

  def choice_and_draw
    @drawn_types = TEXT_TYPE.keys.sample(3)

    @choices = @drawn_types.map { |sym| ext_text(30, TEXT_TYPE[sym]) }

    puts "drawn types : #{@drawn_types}"
    puts "choices: #{@choices}"

    choice(26, @choices.size, *@choices)
  end


  def result_choice_and_draw
    player_choice_index = $game_variables[26]

    return unless @drawn_types && player_choice_index > 0

    # Convertit l’index en symbole choisi
    chosen_type = @drawn_types[player_choice_index - 1]
    return unless chosen_type

    case chosen_type
    when :poison
      @monotype = MonotypePool::POISON_POOL
    when :fire
      @monotype = MonotypePool::FIRE_POOL
    when :electric
      @monotype = MonotypePool::ELECTRIC_POOL
    when :fairy
      @monotype = MonotypePool::FAIRY_POOL
    when :rock
      @monotype = MonotypePool::ROCK_POOL
    when :ghost
      @monotype = MonotypePool::GHOST_POOL
    else
      puts "sus"
    end

  end

  def start_wild_monotypepool
    db_symbol = MonotypePool.random_pokemon(@monotype)
    level = calc_level_curve
    pokemon = PFM::Pokemon.generate_from_hash(id: db_symbol, level: level)
    puts pokemon
    call_battle_wild(pokemon, nil)
  end

  def start_boss_monotypepool
    db_symbol = MonotypePool.random_pokemon(@monotype)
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
end