class Interpreter
  # Nom propre au Klefki : un `calc_level_curve` écraserait celui du DJ20 (même classe Interpreter)
  def calc_level_curve_klefki
    level_curve = {
      0 => 7,
      1 => 13,
      2 => 24,
      3 => 34,
      4 => 41,
      5 => 50
    }
    # Au-delà du dernier palier défini, on garde le plus haut plutôt que de planter sur nil
    badge_count = $game_variables[988].clamp(0, level_curve.keys.max)

    klefki_beaten = $game_variables[Yuki::Var::DJ1_Klefki_Beaten] * 2
    return level_curve[badge_count] + klefki_beaten
  end

  def start_wild_klefki
    level = calc_level_curve_klefki
    pokemon = PFM::Pokemon.generate_from_hash(id: :klefki, level: level)
    call_battle_wild(pokemon, nil)
  end
end