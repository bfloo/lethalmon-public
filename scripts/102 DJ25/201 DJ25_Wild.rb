class Interpreter
  def shiny_haxorus_battle(creature_one)
    badge = $game_variables[988]

    data_one = WILD_FIGHTS[creature_one]
    return unless data_one

    @pokemon_one = [data_one[:ids][badge], data_one[:levels][badge], true]


    call_battle_wild(*@pokemon_one)
  end
end