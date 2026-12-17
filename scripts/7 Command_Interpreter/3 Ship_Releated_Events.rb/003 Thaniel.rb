class Interpreter
  # Moyenne estimée de captures par badge
  BASE_PAR_BADGE = [3, 5, 7, 11, 14, 17]

  # Multiplicateurs selon force_capture (1 à 5) : de ×0.4 à ×1.4
  MULTIPLICATEURS_CAPTURE = [0.4, 0.8, 1.0, 1.2, 1.4]

  def thaniel_defi
    force_capture = rand(1..5)
    nb_badges = $game_variables[988]

    base = BASE_PAR_BADGE[nb_badges] || BASE_PAR_BADGE.last
    multiplicateur = MULTIPLICATEURS_CAPTURE[force_capture - 1]

    # Valeur de base arrondie + légère variation aléatoire (±2), plancher à 1
    nb_capture_allié = [(base * multiplicateur).round + rand(-2..2), 1].max

    $game_variables[951] = nb_capture_allié
  end
end