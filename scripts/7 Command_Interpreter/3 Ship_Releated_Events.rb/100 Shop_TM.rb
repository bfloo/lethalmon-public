class Interpreter
  # Table de correspondance des types aux objets vendues pour 0 à 2 badges
  TYPE_SHOP_ITEMS_1 = {
    fire: [:tm13, :tm38, :tm68],
    water: [:tm36, :tm45, :tm55, :tm83],
    grass: [:tm10, :tm50, :tm88],
    electric: [:tm14, :tm66, :tm82, :tm90, :tm93,],
    ice: [:tm27, :tm51, :tm64, :tm67],
    fighting: [:tm42, :tm43, :tm63, :tm75],
    psychic: [:tm17, :tm18, :tm21, :tm44, :tm60, :tm61, :tm62, :tm69, :tm70, :tm71, :tm72, :tm91],
    dark: [:tm23, :tm37, :tm47, :tm57, :tm58, :tm59, :tm85, :tm97],
    ghost: [:tm65, :tm77, :tm86],
    ground: [:tm15, :tm49, :tm53, :tm81, :tm98],
    flying: [:tm52, :tm78, :tm95],
    steel: [:tm30, :tm96],
    poison: [:tm73, :tm74],
    rock: [:tm22, :tm48, :tm54],
    dragon: [:tm99],
    bug: [:tm07, :tm56],
    fairy: [:tm29, :tm87, :tm89],
    normal: [:tm02, :tm08, :tm09, :tm16, :tm19, :tm24, :tm25, :tm26, :tm31, :tm40, :tm41, :tm46, :tm76, :tm79, :tm94]
  }
  
  # Table de correspondance des types aux objets vendues pour 3 à 5 badges
  TYPE_SHOP_ITEMS_2 = {
    fire: [:tm03, :tm13, :tm34, :tm38, :tm68, :tm92],
    water: [:tm33, :tm36, :tm45, :tm55, :tm83],
    grass: [:tm10, :tm11, :tm12, :tm28, :tm50, :tm88],
    electric: [:tm05, :tm14, :tm66, :tm80, :tm82, :tm90, :tm93,],
    ice: [:tm04, :tm27, :tm35, :tm51, :tm64, :tm67],
    fighting: [:tm42, :tm43, :tm63, :tm75],
    psychic: [:tm17, :tm18, :tm21, :tm44, :tm60, :tm61, :tm62, :tm69, :tm70, :tm71, :tm72, :tm91],
    dark: [:tm23, :tm37, :tm47, :tm57, :tm58, :tm59, :tm85, :tm97],
    ghost: [:tm65, :tm77, :tm86],
    ground: [:tm15, :tm49, :tm53, :tm81, :tm98],
    flying: [:tm06, :tm52, :tm78, :tm95],
    steel: [:tm30, :tm96],
    poison: [:tm73, :tm74],
    rock: [:tm22, :tm32, :tm48, :tm54],
    dragon: [:tm99],
    bug: [:tm07, :tm56],
    fairy: [:tm29, :tm87, :tm89],
    normal: [:tm00, :tm01, :tm02, :tm16, :tm19, :tm24, :tm25, :tm26, :tm31, :tm39, :tm40, :tm41, :tm46, :tm76, :tm79, :tm84, :tm94]
  }
  
  # Table de correspondance des types aux objets vendues pour 6 à 8 badges
  TYPE_SHOP_ITEMS_3 = {
    fire: [:tm03, :tm13, :tm34, :tm38, :tm68, :tm92, :tr02, :tr15, :tr36, :tr41, :tr43, :tr55, :tr88],
    water: [:tm33, :tm36, :tm45, :tm55, :tm83, :tr03, :tr04, :tr16, :tr45, :tr84, :tr98],
    grass: [:tm10, :tm11, :tm12, :tm28, :tm50, :tm88, :tr50, :tr59, :tr65, :tr71, :tr72, :tr77],
    electric: [:tm05, :tm14, :tm66, :tm80, :tm82, :tm90, :tm93, :tr08, :tr09, :tr80, :tr86],
    ice: [:tm04, :tm27, :tm35, :tm51, :tm64, :tm67, :tr05, :tr06],
    fighting: [:tm42, :tm43, :tm63, :tm75, :tr07, :tr21, :tr39, :tr48, :tr53, :tr56, :tr64, :tr99],
    psychic: [:tm17, :tm18, :tm21, :tm44, :tm60, :tm61, :tm62, :tm69, :tm70, :tm71, :tm72, :tm91, :tr11, :tr12, :tr17, :tr25, :tr34, :tr38, :tr40, :tr44, :tr49, :tr69, :tr82, :tr83, :tr97],
    dark: [:tm23, :tm37, :tm47, :tm57, :tm58, :tm59, :tm85, :tm97, :tr32, :tr37, :tr58, :tr68, :tr81, :tr93, :tr95],
    ghost: [:tm65, :tm77, :tm86, :tr33],
    ground: [:tm15, :tm49, :tm53, :tm81, :tm98, :tr10, :tr23, :tr67, :tr87, :tr94],
    flying: [:tm06, :tm52, :tm78, :tm95, :tr66, :tr89],
    steel: [:tm30, :tm96, :tr31, :tr46, :tr52, :tr70, :tr74, :tr79],
    poison: [:tm73, :tm74, :tr22, :tr54, :tr57, :tr73, :tr78, :tr91],
    rock: [:tm22, :tm32, :tm48, :tm54, :tr63, :tr75, :tr76],
    dragon: [:tm99, :tr24, :tr47, :tr51, :tr62],
    bug: [:tm07, :tm56, :tr18, :tr28, :tr60, :tr61, :tr96],
    fairy: [:tm29, :tm87, :tm89, :tr90, :tr92],
    normal: [:tm00, :tm01, :tm02, :tm08, :tm09, :tm16, :tm19, :tm20, :tm24, :tm25, :tm26, :tm31, :tm39, :tm40, :tm41, :tm46, :tm76, :tm79, :tm84, :tm94, :tr00, :tr01, :tr13, :tr14, :tr19, :tr20, :tr26, :tr27, :tr29, :tr30, :tr35, :tr42, :tr85 ]
  }
  
  
  # Catégories de boutique de CT et l'id du texte externe 63 qui les nomme
  CT_SHOP_CATEGORY_TEXT_ID = {
    gym: 87,      # CT d'Arènes
    bonus: 88,    # CT Supplémentaires
    postgame: 103 # CT du Postgame
  }.freeze

  # Ouvre le menu principal de la boutique de CT : le joueur choisit une catégorie,
  # puis un type dans cette catégorie, jusqu'à ce qu'il ressorte
  # @return [void]
  def open_ct_shop_menu
    categories = available_ct_shop_categories
    labels = categories.map { |category| ext_text(63, CT_SHOP_CATEGORY_TEXT_ID[category]) }

    while (category = ct_shop_choice(ext_text(23, 135), categories, labels))
      open_ct_shop(category)
    end
  end

  # Ouvre une catégorie de boutique de CT : liste les types débloqués de cette
  # catégorie puis lance la boutique du type choisi
  # @param category [Symbol] :gym, :bonus ou :postgame
  # @return [void]
  def open_ct_shop(category)
    types = ct_shop_types(category)
    labels = types.map { |type| ext_text(23, 132) + ext_text(30, get_type_index(type)) }

    while (type = ct_shop_choice(ext_text(63, 89), types, labels))
      launch_tm_shop_for_type(type)
    end
  end

  # Affiche un choix complété par l'option "Retour" et renvoie la valeur retenue
  # @note display_message_and_wait referme la fenêtre et fait toujours pointer
  #   l'annulation sur le dernier choix, donc annuler revient à ressortir
  # @param prompt [String] le message affiché avec le choix
  # @param items [Array] les valeurs associées aux choix
  # @param labels [Array<String>] les libellés affichés, dans le même ordre
  # @return [Object, nil] la valeur choisie, nil si le joueur ressort
  def ct_shop_choice(prompt, items, labels)
    items[$scene.display_message_and_wait(prompt, 1, *labels, ext_text(24, 7))]
  end

  # Catégories de boutique proposées au joueur
  # @note Le postgame n'existe qu'en mode infini, et une catégorie dont aucun type
  #   n'est débloqué n'est pas affichée
  # @return [Array<Symbol>] les catégories à afficher
  def available_ct_shop_categories
    categories = %i[gym bonus]
    categories << :postgame if $game_switches[Yuki::Sw::INFINITE_MODE]

    categories.reject { |category| ct_shop_types(category).empty? }
  end

  # Types proposés par une catégorie de boutique
  # @note Le postgame regroupe tout ce que le joueur n'a débloqué ni en arène ni en
  #   bonus : les arènes jamais tirées, et celles qu'il a perdues
  # @param category [Symbol] :gym, :bonus ou :postgame
  # @return [Array<Symbol>] les types de la catégorie
  def ct_shop_types(category)
    case category
    when :gym then $type_won.list_types
    when :bonus then $type_got.list_types
    when :postgame then TYPE_SHOP_ITEMS_3.keys - $type_won.list_types - $type_got.list_types
    else []
    end
  end

  # Ceci est lancé juste après que le joueur ait fait le choix d'ouvrir une boutique de CT (ou non)
  # @deprecated Conservé pour les events qui construisent encore @type_mapping eux-mêmes
  def ct_shop_chosen
    # Le choix du joueur étant stocké dans la variable 26, on récupère l'indexe de son choix 
    # Et on le fait correspondre à @type_mapping qui a le bon type d'initialisé au même indexe que son choix
    player_choice = $game_variables[26]
    chosen_type = @type_mapping[player_choice]
    
    if chosen_type
      launch_tm_shop_for_type(chosen_type)
    else
      puts "Annulation sélectionné"
    end
  end

  # @deprecated Conservé pour les events qui construisent encore @type_mapping_two eux-mêmes
  def ct_shop_chosen_two
    # Le choix du joueur étant stocké dans la variable 26, on récupère l'indexe de son choix
    # Et on le fait correspondre à @type_mapping qui a le bon type d'initialisé au même indexe que son choix
    player_choice = $game_variables[26]
    chosen_type = @type_mapping_two[player_choice]
    
    if chosen_type
      launch_tm_shop_for_type(chosen_type)
    else
      puts "Annulation sélectionné"
    end
  end

  def launch_tm_shop_for_type(type)
    # Obtenir la liste des objets de la boutique pour le type en question
    # type est le Type que l'on a récupéré dans chosen_type
    items = tm_shop_items_for_type(type)

    if items
      # Lancer la boutique avec les objets du type
      open_shop(items, show_background: true)
    else
      # Gérer le cas où le type est invalide
      log_error("Erreur : aucun objet trouvé pour le type #{type}.")
    end
  end

  # Récupère la table de CT à utiliser suivant le nombre de badges
  # @note Au-delà du dernier palier (postgame, mode infini) on reste sur la table
  #   la plus complète
  # @param type [Symbol] le type dont on veut les CT
  # @return [Array<Symbol>, nil] la liste des objets, nil si le type est invalide
  def tm_shop_items_for_type(type)
    case $game_variables[Yuki::Var::Badge_Count]
    when 0..1
      TYPE_SHOP_ITEMS_1[type.to_sym]
    when 2..3
      TYPE_SHOP_ITEMS_2[type.to_sym]
    else
      TYPE_SHOP_ITEMS_3[type.to_sym]
    end
  end
end