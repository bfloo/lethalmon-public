class Interpreter
  # Configurations de dresseurs pour l'Arène d'Erika.
  # Chaque ligne : un scénario aléatoire.
  # Chaque colonne : une variation selon gv[988] (nombre de badges).
  DRESSEUR_ERIKA_1 = [
    [31, 46, 211, 548, 724],
    [34, 47, 212, 549, 725]
  ]
  DRESSEUR_ERIKA_2 = [
    [37, 48, 213, 550, 726],
    [39, 49, 214, 551, 727]
  ]

  DRESSEUR_FLO_1 = [
    [32, 51, 215, 553, 729],
    [35, 52, 216, 554, 730]
  ]
  DRESSEUR_FLO_2 = [
    [38, 54, 218, 555, 731],
    [40, 53, 217, 556, 732]
  ]

  DRESSEUR_RACHID_1 = [
    [33, 56, 219, 558, 734],
    [36, 57, 220, 559, 735]
  ]
  DRESSEUR_RACHID_2 = [
    [41, 59, 221, 560, 736],
    [42, 58, 222, 561, 737]
  ]

  # Lance un combat de dresseur d’Arène à partir d’un tableau de configurations.
  # @param dresseur [Array<Array<Integer, nil>>] Tableau 2D d’IDs de dresseurs.
  # @raise [RuntimeError] Si aucun ID n’est trouvé.
  def battle_trainers_gym(dresseur)
    random = rand(2)         # Choix aléatoire de scénario
    gv_value = gv[988]       # Indice selon les badges
    trainer_id = dresseur[random][gv_value]

    raise 'ID de dresseur manquant !' if trainer_id.nil?

    start_trainer_battle(trainer_id, disable: nil, enable: 'B')
  end
end