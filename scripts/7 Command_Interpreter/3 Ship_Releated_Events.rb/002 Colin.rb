class Interpreter

  def handle_colin_dialogues
    case $game_variables[Yuki::Var::Combi_Recup]
    when 0
      $scene.display_message(ext_text(76, 24))
      show_a_pokemon_to_colin
    when 1..2
      PFM::Text.set_variable("[POKE]", $user_data[:bugtype_poke].name)
      colin_choice(ext_text(76, 25))
      PFM::Text.reset_variables
      case $game_variables[26]
      when 1
        show_a_pokemon_to_colin
      when 2
        change_suit
      when 3
      $scene.display_message(ext_text(76, 28))
      return
      end
    when 3
      PFM::Text.set_variable("[POKE]", $user_data[:bugtype_poke].name)
      question = [ext_text(76, 27), ext_text(24, 4)]
      choice(26, 2, *question)
      $scene.display_message(ext_text(76, 25))
      PFM::Text.reset_variables
      case $game_variables[26]
      when 1
        change_suit
      when 2
        $scene.display_message(ext_text(76, 28))
        return
      end
    end
  end


  def colin_choice(message)
    question = [ext_text(76, 26), ext_text(76, 27), ext_text(24, 4)]
    choice(26, 3, *question)
    $scene.display_message(message)
  end

  def show_a_pokemon_to_colin
    call_party_menu
    return $scene.display_message(ext_text(76, 28)) if $actors[gv[Yuki::Var::Party_Menu_Sel]] == -1

    pokemon = $actors[gv[Yuki::Var::Party_Menu_Sel]]

    is_electric = pokemon.type_electric?
    is_grass    = pokemon.type_grass?
    is_dragon   = pokemon.type_dragon?

    already_electric = $game_switches[Yuki::Sw::Combi_Jaune]
    already_grass    = $game_switches[Yuki::Sw::Combi_Verte]
    already_dragon   = $game_switches[Yuki::Sw::Combi_Bleue]

    new_electric = is_electric && !already_electric
    new_grass    = is_grass    && !already_grass
    new_dragon   = is_dragon   && !already_dragon

    relevant_types = is_electric || is_grass || is_dragon

    # Cas 1 : aucun des trois types
    unless relevant_types
      $scene.display_message(ext_text(76, 29)) # message "aucun type intéressant"
      return
    end

    # Cas 3 / 5 partiel : tous les types présentés étaient déjà connus
    unless new_electric || new_grass || new_dragon
      $scene.display_message(ext_text(76, 30)) #  message "type(s) déjà connu(s)"
      return
    end

    # Activation des switches pour les nouveaux types
    $game_switches[Yuki::Sw::Combi_Jaune] = true if new_electric
    $game_switches[Yuki::Sw::Combi_Verte] = true if new_grass
    $game_switches[Yuki::Sw::Combi_Bleue] = true if new_dragon

    new_types_count = [new_electric, new_grass, new_dragon].count(true)

    if new_types_count == 1
      # Cas 2 : un seul nouveau type
      if new_electric
        $scene.display_message(ext_text(76, 17)) # "Oh... Un type Électrik ! combinaison jaune"
        $game_variables[Yuki::Var::Combi_Recup] += 1
        $quests.complete_custom_objective(8, 0)
        $quests.check_up_signal
      elsif new_grass
        $scene.display_message(ext_text(76, 19)) # "Oh... Un type Plante ! combinaison verte"
        $game_variables[Yuki::Var::Combi_Recup] += 1
        $quests.complete_custom_objective(8, 1)
        $quests.check_up_signal
      elsif new_dragon
        $scene.display_message(ext_text(76, 18)) # "Oh... Un type Dragon ! combinaison bleue"
        $game_variables[Yuki::Var::Combi_Recup] += 1
        $quests.complete_custom_objective(8, 2)
        $quests.check_up_signal
      end
    else
      # Cas 4 : deux nouveaux types à la fois -> message principal puis message secondaire
      if new_electric && new_grass
        $scene.display_message(ext_text(76, 17)) # message principal Électrik
        $scene.display_message(ext_text(76, 20)) # "Attends... aussi type Plante !"
        $game_variables[Yuki::Var::Combi_Recup] += 2
        $quests.complete_custom_objective(8, 0)
        $quests.complete_custom_objective(8, 1)
        $quests.check_up_signal
      elsif new_electric && new_dragon
        $scene.display_message(ext_text(76, 17)) # message principal Électrik
        $scene.display_message(ext_text(76, 21)) # "Attends... aussi type Dragon !"
        $game_variables[Yuki::Var::Combi_Recup] += 2
        $quests.complete_custom_objective(8, 0)
        $quests.complete_custom_objective(8, 2)
        $quests.check_up_signal
      elsif new_grass && new_dragon
        $scene.display_message(ext_text(76, 19)) # message principal Plante
        $scene.display_message(ext_text(76, 21)) # "Attends... aussi type Dragon !"
        $game_variables[Yuki::Var::Combi_Recup] += 2
        $quests.complete_custom_objective(8, 1)
        $quests.complete_custom_objective(8, 2)
        $quests.check_up_signal
      end
    end
  end

  SUIT_DATA = {
    'player' => 'hero_01_ethan',
    'yellow' => 'hero_03_yellow',
    'green'  => 'hero_02_green',
    'blue'   => 'hero_04_blue'
  }.freeze
  def change_suit
    current = $game_player.charset_base

    # Reconstruit proprement
    options = []
    options << ext_text(76, 31) unless current == 'player'                                             # texte "Rouge / Défaut"
    options << ext_text(76, 32) if $game_switches[Yuki::Sw::Combi_Jaune] && current != 'yellow'        # texte "Jaune"
    options << ext_text(76, 33) if $game_switches[Yuki::Sw::Combi_Verte] && current != 'green'         # texte "Verte"
    options << ext_text(76, 34) if $game_switches[Yuki::Sw::Combi_Bleue] && current != 'blue'          # texte "Bleue"
    options << ext_text(24, 4)                                                                         # Annuler

    cancel_index = options.size
    choice(26, cancel_index, *options)
    $scene.display_message(ext_text(76, 36))

    chosen = $game_variables[26]
    return if chosen == cancel_index

    # Reconstruit la même liste (sans Annuler) pour mapper l'index au bon set
    suits = []
    suits << 'player' unless current == 'player'
    suits << 'yellow' if $game_switches[Yuki::Sw::Combi_Jaune] && current != 'yellow'
    suits << 'green'  if $game_switches[Yuki::Sw::Combi_Verte]  && current != 'green'
    suits << 'blue'   if $game_switches[Yuki::Sw::Combi_Bleue]  && current != 'blue'

    selected_suit = suits[chosen - 1]
    graphic_name  = SUIT_DATA[selected_suit]

    $game_player.set_appearance_set(selected_suit)

    actor = $game_actors[1]
    actor&.set_graphic(actor.character_name, 0, graphic_name, 0)

    $scene.display_message(ext_text(76, 35)) # "Et voilà ! Ta nouvelle combinaison te plaît ?"
  end
end