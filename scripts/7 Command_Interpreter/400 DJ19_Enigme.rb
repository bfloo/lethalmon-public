class Interpreter

  def question1
    if $game_switches[896] == true # Si le joueur a décidé de parler à la porte gauche

      if $game_switches[897] == true # Si la porte gauche dit la vérité
        $scene.display_message(ext_text(62,18)) # Réponds " la porte de droite "
      else # Si la porte gauche ment
        $scene.display_message(ext_text(62,19)) # Réponds " la porte gauche "
      end

    elsif $game_switches[895] == true # Si le joueur a décidé de parler à la porte droite

      if $game_switches[897] == true # Si la porte droite ment
        $scene.display_message(ext_text(62,18)) # Réponds " la porte de droite "
      else # Si la porte droite dit la vérité
        $scene.display_message(ext_text(62,19)) # Réponds " la porte gauche "
      end

    end
  end

end