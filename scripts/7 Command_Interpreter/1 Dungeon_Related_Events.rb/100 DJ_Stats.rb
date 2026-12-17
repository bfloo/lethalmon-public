class Interpreter
  # Setup des variables pour afficher les stats à la fin du Donjon
  def dj_stats_setup
    $game_variables[Yuki::Var::Skipped_Steps_Before_DJ] = $game_variables[Yuki::Var::Skipped_Steps]
    $game_variables[Yuki::Var::Caught_Before_DJ] = $game_variables[Yuki::Var::Caught_Pokemon]
    $game_variables[Yuki::Var::Seen_Before_DJ] = $game_variables[Yuki::Var::Total_Wild_Seen]
    $game_variables[Yuki::Var::Picked_Item] = 0
  end

  # Calcule des stats
  def dj_stats_calc
    # 4 Stats : Nmbr de Pas, Nmbr de Rencontres, Nmbr de Poké Capturé, Nmbr d'objets ramassés
    # Nmbr de Pas est déjà gérer dans PFM.handle_end_dungeon
    # Les objets a ramassés sont juste reset à l'entrer d'un donjon. On a pas à faire de calculs
    $game_variables[Yuki::Var::Caught_After_DJ] = $game_variables[Yuki::Var::Caught_Pokemon] - $game_variables[Yuki::Var::Caught_Before_DJ]
    $game_variables[Yuki::Var::Skipped_Steps_After_DJ] = $game_variables[Yuki::Var::Skipped_Steps] - $game_variables[Yuki::Var::Skipped_Steps_Before_DJ]
    $game_variables[Yuki::Var::StepDoneLastDJ] += $game_variables[Yuki::Var::Skipped_Steps_After_DJ]
    $game_variables[Yuki::Var::Seen_After_DJ] = $game_variables[Yuki::Var::Total_Wild_Seen] - $game_variables[Yuki::Var::Seen_Before_DJ]
  end
end