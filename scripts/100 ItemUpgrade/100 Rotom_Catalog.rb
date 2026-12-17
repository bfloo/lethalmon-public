class Interpreter

  def change_rotom_form
    return $scene.display_message(ext_text(80, 9)) if already_this_form?

    rotom_moves = [:air_slash, :hydro_pump, :overheat, :leaf_storm, :blizzard]
    case $game_variables[26]
    when 1
      $actors[gv[43]].form = 0
      rotom_moves.each { |db_symbol| $actors[gv[43]].forget_skill(db_symbol, delete_from_learnt: true) }
    when 2
      $actors[gv[43]].form = 1
      rotom_moves.each { |db_symbol| $actors[gv[43]].forget_skill(db_symbol, delete_from_learnt: true) }
      skill_learn(gv[43], :overheat)
    when 3
      $actors[gv[43]].form = 3
      rotom_moves.each { |db_symbol| $actors[gv[43]].forget_skill(db_symbol, delete_from_learnt: true) }
      skill_learn(gv[43], :blizzard)
    when 4
      $actors[gv[43]].form = 4
      rotom_moves.each { |db_symbol| $actors[gv[43]].forget_skill(db_symbol, delete_from_learnt: true) }
      skill_learn(gv[43], :air_slash)
    when 5
      $actors[gv[43]].form = 5
      rotom_moves.each { |db_symbol| $actors[gv[43]].forget_skill(db_symbol, delete_from_learnt: true) }
      skill_learn(gv[43], :leaf_storm)
    when 6
      $actors[gv[43]].form = 2
      rotom_moves.each { |db_symbol| $actors[gv[43]].forget_skill(db_symbol, delete_from_learnt: true) }
      skill_learn(gv[43], :hydro_pump)
    when 7
      return
    end
    $scene.display_message(ext_text(80, 10))
  end

  def already_this_form?
    case $game_variables[26]
    when 1
      return true if $actors[gv[43]].form == 0
    when 2
      return true if $actors[gv[43]].form == 1
    when 3
      return true if $actors[gv[43]].form == 3
    when 4
      return true if $actors[gv[43]].form == 4
    when 5
      return true if $actors[gv[43]].form == 5
    when 6
      return true if $actors[gv[43]].form == 2
    end
  end
end