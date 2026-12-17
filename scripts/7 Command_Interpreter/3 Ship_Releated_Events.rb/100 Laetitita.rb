class Interpreter

  CANT_BE_SOLD = %i[nihilego buzzwole pheromosa xurkitree celesteela kartana guzzlord necrozma naganadel stakataka blacephalon poipole arceus cosmog cosmoem lunala solgaleo]

  def can_sell?
    if $actors.size == 0
      $scene.display_message(ext_text(23,16))

      return false
    end
    if PFM.game_state.pokemon_alive == 1 || $actors.size == 1
      $scene.display_message(ext_text(23,17))

      return false
    end

    return true
  end

  def can_sell_this_pokemon?
    if CANT_BE_SOLD.include?($actors[$game_variables[43]].db_symbol)
      $scene.display_message(ext_text(42,28))

      return false
    end

    return false if $actors[$game_variables[43]].captured_with == 16
    return true
  end

  # Utile pour le StorageSell
  def self.can_sell_pokemon?(pokemon)
    return !CANT_BE_SOLD.include?(pokemon.db_symbol)
  end

  def selling_message
    # Shiny sans Pokérus
    if $actors[$game_variables[43]].shiny? && $actors[$game_variables[43]].pokerus == 0
      $scene.display_message(ext_text(23,18))
      $scene.display_message(ext_text(23,19))
    # Pokérus sans Shiny
    elsif !$actors[$game_variables[43]].shiny? && $actors[$game_variables[43]].pokerus == 1
      $scene.display_message(ext_text(42,19))
      $scene.display_message(ext_text(42,20))
      $scene.display_message(ext_text(42,21))
    # Shiny et Pokérus
    elsif $actors[$game_variables[43]].shiny? && $actors[$game_variables[43]].pokerus == 1
      $scene.display_message(ext_text(42,22))
      $scene.display_message(ext_text(42,20))
      $scene.display_message(ext_text(42,23))
    # Rien
    else

    end

    return if $game_switches[919] == true

    if $actors[$game_variables[43]].status != 0
      $scene.display_message(ext_text(42,25))
      $scene.display_message(ext_text(42,26))
      $game_switches[919] = true
    elsif $actors[$game_variables[43]].dead?
      $scene.display_message(ext_text(42,24))
      $scene.display_message(ext_text(42,26))
      $game_switches[919] = true
    else

    end
  end

  def self.sell_poke_increment_honnor
    sold_pokemon = $game_variables[943]
    $game_variables[Yuki::Var::Honor_Level] += 1 if sold_pokemon % 5 == 0 && sold_pokemon.between?(5, 30)
  end

end
