module GamePlay
  class PokemonStorage
    # Le SDK référence [:text_get, 33, 207/208] pour ces 2 entrées, mais notre
    # fichier 100033.csv ne va que jusqu'à l'index 206 (texte absent du projet).
    # On redirige vers 83.csv (celui du sous-menu national/régional) plutôt que
    # d'étendre 100033.csv, qui est partagé par beaucoup d'autres écrans.
    CHOICE_BOX_OPTIONS[3] = [:ext_text, 83, 5] # Sort current box
    CHOICE_BOX_OPTIONS[4] = [:ext_text, 83, 6] # Sort all boxes

    private

    # Redéfinition complète nécessaire car CHOICE_BOX_OPTIONS[i] est référencé
    # par index en dur dans la méthode PSDK d'origine (pokemonsdk\...\005 Choice.rb).
    # Le SDK fournit déjà 6 entrées (name/theme/add/sort_current/sort_all/remove) :
    # on garde ses libellés et branche "sort_current"/"sort_all" sur nos sous-menus
    # national/régional plutôt que sur son tri automatique.
    def choice_box_option
      choices = PFM::Choice_Helper.new(Yuki::ChoiceWindow::But, true, 999)
      choices
        .register_choice(send(*CHOICE_BOX_OPTIONS[0]), on_validate: method(:change_box_name))
        .register_choice(send(*CHOICE_BOX_OPTIONS[1]), on_validate: method(:change_box_theme))
        .register_choice(send(*CHOICE_BOX_OPTIONS[2]), on_validate: method(:add_new_box))
        .register_choice(send(*CHOICE_BOX_OPTIONS[3]), on_validate: method(:choice_sort_current_box_menu), disable_detect: method(:current_box_empty_for_sort?))
        .register_choice(send(*CHOICE_BOX_OPTIONS[4]), on_validate: method(:choice_sort_all_boxes_menu), disable_detect: method(:storage_empty_for_sort?))
        .register_choice(send(*CHOICE_BOX_OPTIONS[5]), on_validate: method(:remove_box), disable_detect: method(:current_box_non_empty?))

      @base_ui.show_win_text(format(send(*MESSAGE_BOX_OPTIONS), box: @storage.current_box_object.name))
      choices.display_choice(@viewport, *choice_coordinates(choices), nil, on_update: method(:update_graphics), align_right: true)
      @base_ui.hide_win_text
      refresh
    end

    # current_box_non_empty? (PSDK, 002 Logic.rb) renvoie true si la boîte
    # CONTIENT des Pokémon : on l'inverse ici sous un nom sans ambiguïté.
    # @return [Boolean]
    def current_box_empty_for_sort?
      !current_box_non_empty?
    end

    # @return [Boolean] true si aucune boîte ne contient de Pokémon
    def storage_empty_for_sort?
      !@storage.any_pokemon? { true }
    end

    # Sous-menu de choix du critère de tri pour la boîte courante
    def choice_sort_current_box_menu
      choice_sort_dex_menu(method(:sort_current_box_national), method(:sort_current_box_regional))
    end

    # Sous-menu de choix du critère de tri pour l'ensemble du stockage
    def choice_sort_all_boxes_menu
      choice_sort_dex_menu(method(:sort_all_boxes_national), method(:sort_all_boxes_regional))
    end

    # Sous-menu générique national/régional (miroir de choice_y_menu du Bag)
    # @param national_action [Method] action déclenchée sur le choix national
    # @param regional_action [Method] action déclenchée sur le choix régional
    def choice_sort_dex_menu(national_action, regional_action)
      choices = PFM::Choice_Helper.new(Yuki::ChoiceWindow::But, true, 999)
      choices
        .register_choice(ext_text(83, 1), on_validate: national_action)
        .register_choice(ext_text(83, 2), on_validate: regional_action)
        .register_choice(ext_text(83, 3))

      @base_ui.show_win_text(ext_text(83, 4))
      choices.display_choice(@viewport, *choice_coordinates(choices), nil, on_update: method(:update_graphics), align_right: true)
      @base_ui.hide_win_text
    end

    def sort_current_box_national
      @storage.sort_box_by_dex(@storage.current_box, :national)
    end

    def sort_current_box_regional
      @storage.sort_box_by_dex(@storage.current_box, :regional)
    end

    def sort_all_boxes_national
      @storage.sort_all_boxes_by_dex(:national)
    end

    def sort_all_boxes_regional
      @storage.sort_all_boxes_by_dex(:regional)
    end
  end
end
