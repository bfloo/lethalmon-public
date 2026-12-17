=begin

Code plus utilisé.
class Interpreter
  # Vérifie les quotas et les succès chez le vendeur
  def check_vendeur
    incrementation_pokemon
    check_quota
  end

  # Incrémente chaque variable liée à la vente d'un Pokémon
  def incrementation_pokemon
    $game_variables[943] += 1 # +1 pour chaque Pokémon vendu

    # Une récompense tous les 5 Pokémon vendus (max 30)
    if $game_variables[943] % 5 == 0 && $game_variables[943] <= 30
      msg_nbr_vendu
      recompense_nbr_vendu
    end

    # Récupération des types (évite les erreurs si type2 est nil)
    type1 = data_type($user_data[:last_sold].type1)&.db_symbol
    type2 = data_type($user_data[:last_sold].type2)&.db_symbol

    # Incrémentation des types et récompenses
    if type1
      incrementation_type(type1)
      recompense_type(type1)
    end
    if type2 && type2 != :__undef__
      incrementation_type(type2)
      recompense_type(type2)
    end
  end

  # Incrémente la variable correspondant au type du Pokémon vendu
  def incrementation_type(type)
    type_to_var = {
      fire: 601, water: 602, grass: 603, electric: 604, ice: 605,
      fighting: 606, psychic: 607, dark: 608, ghost: 609, ground: 610,
      flying: 611, steel: 612, poison: 613, rock: 614, dragon: 615,
      bug: 616, fairy: 617, normal: 618
    }

    if (var_index = type_to_var[type])
      $game_variables[var_index] ||= 0  # S'assure que la variable existe
      $game_variables[var_index] += 1
    end
  end

  def msg_nbr_vendu
    MESSAGES[:sold_pokemon] = proc { ext_text(42, 15) }
    show_message(:sold_pokemon)
  end

  # Gère les récompenses pour chaque type
  def recompense_type(type)
    type_to_var = {
      fire: 601, water: 602, grass: 603, electric: 604, ice: 605,
      fighting: 606, psychic: 607, dark: 608, ghost: 609, ground: 610,
      flying: 611, steel: 612, poison: 613, rock: 614, dragon: 615,
      bug: 616, fairy: 617, normal: 618
    }

    boost_items = {
      fire: :charcoal, water: :mystic_water, grass: :miracle_seed, electric: :magnet,
      ice: :never_melt_ice, fighting: :black_belt, psychic: :twisted_spoon, dark: :black_glasses,
      ghost: :spell_tag, ground: :soft_sand, flying: :sharp_beak, steel: :metal_coat,
      poison: :poison_barb, rock: :hard_stone, dragon: :dragon_fang, bug: :silver_powder,
      fairy: :pixie_plate, normal: :silk_scarf
    }

    recompenses_generiques = {
      1 => [:poke_ball, 1],
      3 => [:exp_candy_s, 1],
      5 => [:poke_ball, 3],
      8 => [:great_ball, 1]
    }

    # Correspondance des types symboliques avec leurs ID PSDK
    type_symbol_to_id = {
      normal: 1, fire: 2, water: 3, electric: 4, grass: 5, ice: 6, fighting: 7, poison: 8,
      ground: 9, flying: 10, psychic: 11, bug: 12, rock: 13, ghost: 14, dragon: 15, steel: 16, dark: 17, fairy: 18
    }

    # Crée une copie unique pour chaque type
    recompenses_par_type = {}
    boost_items.each do |t, item|
      recompenses_par_type[t] = recompenses_generiques.dup
      recompenses_par_type[t][10] = [item, 1] # Ajoute l'item boost au palier 10
    end

    if (var_index = type_to_var[type])
      sold_count = $game_variables[var_index] || 0
      if (reward = recompenses_par_type[type][sold_count])

        $game_variables[619] = $game_variables[var_index]
        # Récupère l'ID du type et son nom
        type_id = type_symbol_to_id[type]
        type_name = data_type(type_id).name


        PFM::Text.set_variable('[TYPE]', type_name)
        if $game_variables[619] == 1
          $scene.display_message(ext_text(42,17))
        else 
          $scene.display_message(ext_text(42,16))
        end
        PFM::Text.reset_variables

        give_item(*reward)
      end
    end
  end

  # Donne une récompense en fonction du nombre total de Pokémon vendus
  def recompense_nbr_vendu
    rewards = {
      5 => [:poke_ball, 5],
      10 => [:great_ball, 3],
      15 => [:great_ball, 3],
      20 => [:great_ball, 5],
      25 => [:ultra_ball, 2],
      30 => [:ultra_ball, 3]
    }

    if (reward = rewards[$game_variables[943]])
      give_item(*reward)
    else
      log_debug("Le joueur a récupéré toutes les récompenses")
    end
  end

  
  def quota_du_jour
    # On désactive ce switch, qui est la sécurité pour éviter de claim plusieurs fois la récompense du jour
    $game_switches[935] = false
    # On remets à 0 l'argent que le joueur a gagné la veille en vendant des Poké
    $game_variables[939] = 0
    # variable 988 = nombre de badges du joueur
    quota_a_depasse = [1800..2300, 2600..3200, 3500..4500, 4800..6000]
    # Génération du quota du jour 
    $game_variables[940] = rand(quota_a_depasse[$game_variables[988]])
    # Génération de la récompense 
    $game_variables[938] = ($game_variables[940] / 2).to_i
  end

  def check_quota
    # Claim de la récompense
    if $game_variables[939] >= $game_variables[940] && $game_switches[935] == false
      $game_switches[935] = true
      $scene.display_message(ext_text(48,3))
      Audio.se_play('audio/se/purchase_sound')
      party.add_money($game_variables[938])
      $scene.display_message(ext_text(48,4))
    end
  end
end

=end