class Interpreter
  def remise_bonbon_xp
    liste_remise = []
    
    case $game_variables[988] # Nombre de badges
    when 0..1
      liste_remise = [1, 2, 3]
    when 2..3
      liste_remise = [2, 3, 4, 5, 6, 7]
    when 4
      liste_remise = [5, 6, 7, 8, 9, 10]
    when 5
      liste_remise = [10, 11, 12]
    else
      log_error("Nombre de badge anormal")
    end
    
    tirage = liste_remise.sample
    
    case tirage
    when 1
      # Lot Premier Pas
      message(ext_text(29, 1))
      give_item(:exp_candy_xs, 2)
      give_item(:exp_candy_s) 
    when 2
      # Lot Petit Départ
      message(ext_text(29, 0))
      give_item(:exp_candy_xs, 5)
    when 3
      # Lot Énergie Initiale
      message(ext_text(29, 2))
      give_item(:exp_candy_xs, 3)
      give_item(:exp_candy_s, 2)
    when 4
      # Lot Croissance
      message(ext_text(29, 3))
      give_item(:bonbon_exp_m, 4)
      give_item(:exp_candy_s, 3)
    when 5
      # Lot Force Montante
      message(ext_text(29, 4))
      give_item(:bonbon_exp_m)
      give_item(:exp_candy_l, 2)
    when 6
      # Lot Progrès
      message(ext_text(29, 5))
      give_item(:bonbon_exp_m, 4)
      give_item(:exp_candy_l, 1)
    when 7
      # Lot Puissance Accélérée
      message(ext_text(29, 6))
      give_item(:bonbon_exp_m, 3)
      give_item(:exp_candy_s, 2)
    when 8
      # Lot Évolution Rapide
      message(ext_text(29, 7))
      give_item(:exp_candy_l, 1)
      give_item(:exp_candy_xl, 1)
    when 9
      # Lot Stratégie Complète
      message(ext_text(29, 10))
      give_item(:exp_candy_xs, 3)
      give_item(:bonbon_exp_m, 2)
      give_item(:exp_candy_xl, 1)
    when 10
      # Lot Maîtrise Suprême
      message(ext_text(29, 8))
      give_item(:exp_candy_s, 3)
      give_item(:bonbon_exp_m, 4)
      give_item(:exp_candy_xl, 1)
    when 11
      # Lot Champion
      message(ext_text(29, 9))
      give_item(:exp_candy_l, 3)
      give_item(:exp_candy_xl, 2)
    when 12
      # Lot Grand Final
      message(ext_text(29, 11))
      give_item(:bonbon_exp_m, 2)
      give_item(:exp_candy_l, 2)
      give_item(:exp_candy_xl, 1)
    else
      log_error("Le lot n'est pas tombé !")
    end
  end
end