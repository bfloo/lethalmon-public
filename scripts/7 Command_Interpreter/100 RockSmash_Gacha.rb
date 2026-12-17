class Interpreter
  # Définition des probabilités de chaque rareté
  PROBABILITES_RARETE = {
    "Ultra Rare" => 1.0,
    "Rare" => 9.0,
    "Uncommon" => 30.0,
    "Common" => 60.0
  }

  # Objets regroupés par rareté
  OBJETS_PAR_RARETE = {
    "Ultra Rare" => [:sun_stone, :moon_stone, :fire_stone, :thunder_stone, :water_stone, :leaf_stone, :shiny_stone, :dusk_stone, :dawn_stone],
    "Rare" => [:gemme_bleue, :jolie_pierre_doree, :gold_gem, ],
    "Uncommon" => [:jolie_pierre_bleue, :jolie_pierre_violette, :hard_stone],
    "Common" => [:jolie_pierre, :jolie_pierre_verte, :pierre_electrisee]
  }

  # Sélectionne un élément en fonction de ses probabilités
  def tirer_selon_probabilite(table_probabilites)
    total = table_probabilites.values.sum
    valeur_tiree = rand(total)
    cumul = 0.0

    table_probabilites.each do |element, probabilite|
      cumul += probabilite
      return element if valeur_tiree < cumul
    end
  end

  # Effectue un tirage et donne l'objet au joueur
  def effectuer_tirage
    rarete_tiree = tirer_selon_probabilite(PROBABILITES_RARETE)
    objet_tire = OBJETS_PAR_RARETE[rarete_tiree].sample
    pick_item(objet_tire)
  end
end
