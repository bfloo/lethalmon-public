class Interpreter

  def gym_change_level_cap
    case $game_variables[Yuki::Var::Badge_Count]
    when 0
       $pokemon_party.level_max_limit = 16
    when 1
       $pokemon_party.level_max_limit = 24
    when 2
       $pokemon_party.level_max_limit = 34
    when 3
       $pokemon_party.level_max_limit = 45
    when 4
       $pokemon_party.level_max_limit = 55
    when 5
       $pokemon_party.level_max_limit = 65
    end
  end

  def elite_4_change_level_cap
    case $game_variables[Yuki::Var::Elite4_Beaten]
    when 0 
       $pokemon_party.level_max_limit = 68
       $game_variables[Yuki::Var::Elite4_Beaten] += 1
    when 1
       $pokemon_party.level_max_limit = 68
       $game_variables[Yuki::Var::Elite4_Beaten] += 1
    when 2
       $pokemon_party.level_max_limit = 68
       $game_variables[Yuki::Var::Elite4_Beaten] += 1
    when 3
       $pokemon_party.level_max_limit = 72
       $game_variables[Yuki::Var::Elite4_Beaten] += 1
    when 4
       $pokemon_party.level_max_limit = 72
       $game_variables[Yuki::Var::Elite4_Beaten] += 1
    end
  end

end
