class Interpreter 
  # Give a certain amount of exp to one Pokemon
  # @param index [Integer] the Pokemon index
  # @param amount [Integer] the amount of exp to give
  # @param force_evolution [Boolean] whether to force evolution without player choice
  def give_exp(index, amount, force_evolution: false)
    index = index.clamp(0, $actors.size - 1)
    return if $actors[index].level >= $pokemon_party.level_max_limit || $actors[index].egg?

    @amount = amount
    pokemon = $actors[index]
    exp_to_next_lvl = pokemon.exp_lvl - pokemon.exp

    while @amount >= exp_to_next_lvl
      break if pokemon.level >= $pokemon_party.level_max_limit

      pokemon.exp += exp_to_next_lvl
      @amount -= exp_to_next_lvl
      exp_to_next_lvl = pokemon.exp_lvl - pokemon.exp
      next unless pokemon.exp >= pokemon.exp_lvl

      pokemon.level_up_stat_refresh
      pokemon.update_loyalty
      $game_system.me_play(Configs.sounds.level_up_me)
      PFM::Text.set_num3(pokemon.level.to_s, 1)
      message(parse_text(18, 62, '[VAR 010C(0000)]' => pokemon.given_name))
      PFM::Text.reset_variables
      pokemon.check_skill_and_learn
      id, form = pokemon.evolve_check
      GamePlay.make_pokemon_evolve(pokemon, id, form, force_evolution) if id
    end
    pokemon.exp += @amount unless pokemon.level >= $pokemon_party.level_max_limit
  end
end