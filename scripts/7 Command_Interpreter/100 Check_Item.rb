class Interpreter

  ORBE_LEGENDAIRE = [:orbe_regirock, :orbe_darkrai, :orbe_mew, :orbe_regice, :orbe_kyogre, :orbe_registeel, :orbe_giratina, :orbe_zygarde, :orbe_regigigas, :orbe_mewtwo, :orbe_zacian, :orbe_zamazenta, :orbe_volcanion, :orbe_type0, :orbe_groudon, :orbe_rayquaza, :orbe_celebi, :orbe_dialga, :orbe_palkia, :orbe_reshiram, :orbe_zekrom, :orbe_latias, :orbe_latios, :orbe_ho_oh, :orbe_lugia]


  # Permet de savoir si le joueur a plusieurs orbes dans son sac au moment du dialogue avec Tom
  # N'est pas fait pour être utilisé si le joueur a 0 orbe !
  def plusieurs_orbes?
    orbe_possedees = ORBE_LEGENDAIRE.select { |item| $bag.has_item?(item) }
    return true if orbe_possedees.size >= 2

    return false if orbe_possedees.size == 1

  end

  # Permet de définir le nom de l'orbe dans le texte lorsqu'il n'y en a qu'un dans l'inv. du joueur
  def text_variable_orbe
    orbe_possedees = ORBE_LEGENDAIRE.select { |item| $bag.has_item?(item) }
    nom_orbe = data_item(orbe_possedees.first).name
    PFM::Text.set_variable("[ORBE]", nom_orbe)
  end

  def has_legendary_orb?
    orbe_possedees = ORBE_LEGENDAIRE.select { |item| $bag.has_item?(item) }
    return true if orbe_possedees.size >= 1

    return false if orbe_possedees.size == 0
  end

  def is_placed_item_orb?
    return true if ORBE_LEGENDAIRE.include?(@orb_placed)
    return false

  end

  def is_item_orb?
    return true if ORBE_LEGENDAIRE.include?(@stored_item)
    return false

  end

  # Donne un fossile entier au hasard (la liste est celle de la machine de Jérémy, 101 Fossil_Revival.rb)
  def give_random_fossil
    pick_item(FossilRevival::SINGLE.keys.sample)
  end
end