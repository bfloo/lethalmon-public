class Interpreter
  # Create a Pre Battle zoom
  # @param time [Float] in how many seconds should the animation be done
  # @param from [Float] the starting point of the animation
  # @param to [Float] the ending point of the animation
  def pre_battle_zoom_from(time, from, to)
    return if from == to

    anim = Yuki::Animation.scalar(time, $scene.spriteset.map_viewport, :zoom=, from, to)
    anim.start
    until anim.done?
      anim.update
      Graphics.update
    end
  end

  # Permet de trier les Pokémon entre ceux ayant un objet et ceux n'en ayant pas
  def poketeam_with_object
    # On stocke les Poké qui n'ont pas d'objet ici
    no_item_held = []
    $actors.each do |element|
      if element.item_hold == 0
        no_item_held << element.name
      end
      case no_item_held.size
        # On stocke le résultat dans une variable temporaire pour pouvoir
        # utilisé ce code à différents endroits, au cas où j'en ai besoin ailleurs
      when 0
        # 0 Pokémon sans objet
        $game_variables[26] = 0
      when 1
        # 1 Pokémon sans objet
        $game_variables[26] = 1
        PFM::Text.set_variable("[POKE]", no_item_held.first)
      when 2..6
        # 2 à 6 Pokémon sans objet
        $game_variables[26] = 2
        random_poke = no_item_held.sample
        PFM::Text.set_variable("[POKE]", random_poke)
      else
        log_error("Erreur sur le nombre de Pokémon présent dans l'équipe")
      end
    end
  end

  def add_type_to_won(type, badge_index)
    # Vérifier et compléter les indices manquants dans le tableau
    $user_data[:type_won].fill(nil, $user_data[:type_won].size..badge_index)

    # Ajouter ou remplacer le type à l'index donné
    $user_data[:type_won][badge_index] = type
  end

  def get_type_index(type)
    # Les types correspondent aux entrées du CSV extérieur 30
    type_to_index = {
      fire: 0,  # Feu est à l'index 0
      water: 1, # Eau est à l'index 1
      grass: 2, # Plante est à l'index 2
      electric: 3, # etc...
      ice: 4,
      fighting: 5,
      psychic: 6,
      dark: 7,
      ghost: 8,
      ground: 9,
      flying: 10,
      steel: 11,
      poison: 12,
      rock: 13,
      dragon: 14,
      bug: 15,
      fairy: 16,
      normal: 17
    }
    type_to_index[type]
  end

  def got_all_pass?
    pass_items = [:pass_surf, :passe_force, :passe_coupe, :passe_eclateroc, :passe_cascade, :passe_plongee, :passe_siphon, :passe_escalade]
    result = []
    pass_items.each do |pass|
      result << $bag.has_item?(pass)
    end
    return true if result.all? { |element| element == true}
    return false
  end

  # Commande qui change automatiquement le switch a activé pour chaque badge
  # La commande est a placé après une victoire contre un Champion d'Arène
  # Permet de changer les rencontres sauvages dans les Donjons
  # J'ai ajouté là dedans le fait d'enlever le soin gratuit de l'infimière
  # DJ2 Puits Encounter permets en mode découverte de garder les systemtag Underwater au même niveau que le joueur
  def change_badge_switches
    dj2_puits_encounter if $game_switches[601] == true
    $game_switches[986] = false
    case $game_variables[988]
    when 0
      $game_switches[975] = false
      $game_switches[974] = true
    when 1
      $game_switches[974] = false
      $game_switches[973] = true
    when 2
      $game_switches[973] = false
      $game_switches[972] = true
    when 3
      $game_switches[972] = false
      $game_switches[971] = true
    when 4
      $game_switches[971] = false
      $game_switches[970] = true
    when 5
      $game_switches[970] = false
      $game_switches[969] = true
    when 6
      $game_switches[969] = false
      $game_switches[968] = true
    when 7
      $game_switches[968] = false
      $game_switches[967] = true
    when 8
      $game_switches[967] = true # Pas nécessaire mais c'est pour éviter d'avoir du vide
    else
      log_error("Nombre de badges incorrect")
    end
    $wild_battle.reset
    $wild_battle.load_groups
  end

  # Name of the SE to play when a plessure plate is touched
  Pressure_Plate = 'audio/se/032-switch01'

  # Script qui tourne en Parallel Process
  # Vérifie les events sur lesquels le joueur marche pour les activer/désactiver
  def dj14_regice_puzzle
    cases_surveillees =
    [
      [15, 43, 400], [15, 44, 399], [17, 44, 398], [21, 44, 397], [23, 43, 396],
      [19, 46, 395], [19, 47, 394], [17, 47, 393], [17, 48, 392], [15, 50, 391],
      [21, 48, 390], [23, 50, 389]
    ]
    @last_player_pos ||= [-1, -1]
    px, py = $game_player.x, $game_player.y
    if @last_player_pos != [px, py]
      cases_surveillees.each do |x, y, switch_id|
        if px == x && py == y
          Audio.se_play(Pressure_Plate)
          $game_switches[switch_id] = !$game_switches[switch_id]
          $game_map.need_refresh = true
        end
      end
      @last_player_pos = [px, py]
    end
  end

  # Méthode appelé après la fin d'un donjon ou d'une arène.
  # Permet d'actualisé les PNJ de la map lié à des quêtes ou des évènements.
  def check_quete
    # Quête du Move Reminder
    # Switch 957 = Shop Move Reminder
    if $game_switches[957] == false
      # Si le Self Switch B du Move Reminder est activé (l'event qui se balade avant qu'il ait son stand)
      if get_self_switch('B', 44, 24) == true
        delete_event_forever(44)
        $game_switches[957] = true
      end
    end
    # Si le Self Switch A de Cernunn est activé, c'est que le joueur lui a parlé après avoir vendu 10 Pokémon. On ouvre le stand
    # Switch 945 = Stand de Fusion
    if get_self_switch('A', 46, 24) == true
      delete_event_forever(46)
      $game_switches[945] = true
    end

    # On regarde si le joueur a un orbe de légendaire dans son inventaire pour déplacer Tom a son spot de vendeur
    # Switch 940 est activé lorsque le joueur a affronté un légendaire
    if $game_switches[940] == false && ORBE_LEGENDAIRE.any? { |item| $bag.has_item?(item) }
      delete_event_forever(52)
      $game_switches[940] = true
    end

  end


  # Commande qui permet de donner le graphic de noigrume à un event
  # @param event_id [Integer]
  def set_apricorn_color(event_id)
    character = get_character(event_id)
    apri_clr = rand(1..7)
    case apri_clr
    when 1
      character.set_appearance('apr_Black')
    when 2
      character.set_appearance('apr_blue')
    when 3
      character.set_appearance('apr_Green')
    when 4
      character.set_appearance('apr_Pink')
    when 5
      character.set_appearance('apr_Red')
    when 6
      character.set_appearance('apr_White')
    when 7
      character.set_appearance('apr_Yellow')
    else
      log_error("valeur de apri_clr inexistante")
    end
  end


  def set_sprite_liane
    player_appearance = $game_player.charset_base
    case player_appearance
    when "player"
      $game_variables[Yuki::Var::Liane_Color] = 1
    when "green"
      $game_variables[Yuki::Var::Liane_Color] = 2
    when "yellow"
      $game_variables[Yuki::Var::Liane_Color] = 3
    when "blue"
      $game_variables[Yuki::Var::Liane_Color] = 4
    else
      log_error("valeur player_appearance invalide")
    end
  end

  def set_minecart_color(event_id)
    character = get_character(event_id)
    player_appearance = $game_player.charset_base
    case player_appearance
    when "player"
      character.set_appearance('player_m_minecart')
    when "green"
      character.set_appearance('green_m_minecart')
    when "yellow"
      character.set_appearance('yellow_m_minecart')
    when "blue"
      character.set_appearance('blue_m_minecart')
    else
      log_error("valeur gp invalide")
    end
  end

  # Commande qui donne la Noigrume correspondant à la couleur de l'event
  def give_apricorn
    character = get_character(@event_id).character_name
    case character
    when "apr_Black"
      give_item(:black_apricorn)
    when "apr_blue"
      give_item(:blue_apricorn)
    when "apr_Green"
      give_item(:green_apricorn)
    when "apr_Pink"
      give_item(:pink_apricorn)
    when "apr_Red"
      give_item(:red_apricorn)
    when "apr_White"
      give_item(:white_apricorn)
    when "apr_Yellow"
      give_item(:yellow_apricorn)
    else
      log_error("character_name incorrect")
    end
  end

  def is_a_canide?
    canide = [:vulpix, :ninetales, :growlithe, :arcanine, :snubbull, :granbull, :poochyena, :mightyena, :electrike, :manectric,
    :riolu, :lucario, :lillipup, :herdier, :stoutland, :zorua, :zoroark, :fennekin, :braixen, :delphox,
    :furfrou, :rockruff, :lycanroc, :nickit, :thievul, :yamper, :boltund, :houndour, :houndoom, :zygarde, :zacian, :zamazenta]

    pokemon = $actors[gv[Yuki::Var::Party_Menu_Sel]]
    db_symbol = pokemon.db_symbol

    return true if canide.any?(db_symbol)
  end

  def dj2_puits_encounter
    $game_switches[601] = true
    case $game_variables[988]
    when 0
      $game_switches[966] = true
    when 1
      $game_switches[966] = false
      $game_switches[965] = true
    when 2
      $game_switches[965] = false
      $game_switches[929] = true
    when 3
      $game_switches[929] = false
      $game_switches[916] = true
    when 4
      $game_switches[916] = false
      $game_switches[915] = true
    when 5
      $game_switches[915] = false
      $game_switches[914] = true
    else
      log_error("On a plus de badges que ce que la commande a prévu")
    end
    $wild_battle.reset
    $wild_battle.load_groups
  end

  def tp_xy_setup(x, y)
    $game_variables[101] = x
    $game_variables[102] = y
  end

  #### SHOP MEGA GEMME ####
  #### Pour avoir un texte un peu custom, on récupère le nom d'un Pokémon pouvant méga évoluer

  MEGA_EVOLVABLE = %i[ absol slowbro camerupt venusaur charizard blastoise beedrill pidgeot alakazam gengar kangaskhan pinsir gyarados
  aerodactyl mewtwo ampharos steelix scizor heracross houndoom tyranitar sceptile blaziken swampert gardevoir sableye mawile
  aggron medicham manectric sharpedo altaria banette glalie salamence metagross latias latios lopunny garchomp lucario abomasnow
  gallade audino ]

  # Est ce qu'on a un Poké avec une méga dans l'équipe ?
  def has_mega?
    has_mega = []

    $actors.each do |element|
      if MEGA_EVOLVABLE.include?(element.db_symbol)
        has_mega << element.name
      end
    end

    return false unless has_mega.size >= 1
    return true
  end

  # Récupérer le nom du Poké pouvant méga évoluer
  def get_mega_name
    mega_mon = []

    $actors.each do |element|
      if MEGA_EVOLVABLE.include?(element.db_symbol)
        mega_mon << element.name
      end
    end
    case mega_mon.size
    when 1
      PFM::Text.set_variable("[POKE]", mega_mon.first)
    when 2..6
      random_poke = mega_mon.sample
      PFM::Text.set_variable("[POKE]", random_poke)
    end
  end

  def mega_shop
    open_shop([:absolite, :slowbronite, :cameruptite, :venusaurite, :charizardite_x, :charizardite_y, :blastoisinite, 
      :beedrillite, :pidgeotite, :alakazite, :gengarite, :kangaskhanite, :pinsirite, :gyaradosite, :aerodactylite, :mewtwonite_x,
      :mewtwonite_y, :ampharosite, :steelixite, :scizorite, :heracronite, :houndoominite, :tyranitarite, :sceptilite, :blazikenite,
      :swampertite, :gardevoirite, :sablenite, :mawilite, :aggronite, :medichamite, :manectite, :sharpedonite, :altarianite,
      :banettite, :glalitite, :salamencite, :metagrossite, :lopunnite, :garchompite, :lucarionite, :abomasite, :galladite, 
      :audinite], show_background: true)
  end

  # Start the storage PC
  # Fix pour enlever l'audio
  def start_pc
    GamePlay.open_pokemon_storage_system
  end

  # Commande qui permet en Bad Ending de connaître l'agent qui a fait perdre le joueur et le repositionné correctement
  # Pour la cinématique de fin
  def find_path_agent
    case $game_variables[129]
    when 6
      get_character(6).find_path(to: [gp.x, gp.y + 3])
    when 7
      get_character(7).find_path(to: [gp.x + 1, gp.y + 3])
    when 8
      get_character(8).find_path(to: [gp.x - 1, gp.y + 3])
    when 9
      get_character(9).find_path(to: [gp.x - 2 , gp.y + 3])
    when 10
      get_character(10).find_path(to: [gp.x + 2 , gp.y + 3])
    end
  end
end





