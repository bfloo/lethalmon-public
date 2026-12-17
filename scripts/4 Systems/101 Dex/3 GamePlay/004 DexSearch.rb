module GamePlay
  class Dex
    # Recherche d'un Pokémon par nom (clavier) depuis la page liste du Pokédex.
    # Réutilise le bouton X, laissé libre par le moteur sur cette page, et calque
    # son fonctionnement sur UI::Bag (barre de recherche + regex incrémentale).
    module DexSearch
      # Colonne du bouton X dans la barre de contrôles, sur la page liste.
      SEARCH_BUTTON_INDEX = 1
      # Identifiant du libellé « : search » dans le fichier de textes 9000 (fr/it déjà traduits).
      SEARCH_BUTTON_TEXT_ID = 7

      private

      # Create all the graphics
      def create_graphics
        super
        create_search_bar
      end

      def create_search_bar
        @search_bar = UI::Dex::SearchBar.new(@viewport)
        @search_bar.visible = false
        @search_bar.search_input.init(25, '', on_new_char: method(:search_add), on_remove_char: method(:search_rem))
      end

      # Get the button text for the generic UI.
      def button_texts
        texts = super
        texts[STATE_LIST][SEARCH_BUTTON_INDEX] = ext_text(9000, SEARCH_BUTTON_TEXT_ID)
        return texts
      end

      # Update the UI inputs
      # @return [Boolean] false when an input was consumed
      def update_inputs
        return update_search_input if @searching

        return super
      end

      # Input update while the search bar is open
      # @return [Boolean] false, the search always consumes the input
      def update_search_input
        if Input.trigger?(:A)
          stop_search
        else
          @search_bar.update
        end
        return false
      end

      # Action triggered when X is pressed
      def action_x
        return super unless list_state?

        pool = @presenter.filter_seen(current_dex_data.creatures)
        return play_buzzer_se if pool.empty?

        start_search(pool)
      end

      # Open the search bar and start filtering an empty result set (nothing shown until typing,
      # like UI::Bag's search).
      # @param pool [Array<Studio::Dex::CreatureInfo>] seen creatures eligible to the search
      def start_search(pool)
        play_decision_se
        @base_ui.show_win_text('')
        @base_ui.ctrl.last.visible = false
        @search_bar.visible = true
        sort_sprites
        @searching = ''
        @search_pool = pool
        @saved_keys = Input::Keys[:A].clone
        Input::Keys[:A].clear << Sf::Keyboard::Scancode::Enter
        @selected_creatures = []
        @index = 0
        update_index
      end

      # Close the search bar and restore the list matching the current seen/unseen mode.
      def stop_search
        @searching = false
        @search_bar.visible = false
        @base_ui.hide_win_text
        @base_ui.ctrl.last.visible = true
        Input::Keys[:A].clear.concat(@saved_keys)
        restore_creature_list_after_search
      end

      # Recompute @selected_creatures like mode_switch does, keeping the current creature selected
      # when it's still part of the restored list.
      def restore_creature_list_after_search
        creatures = current_dex_data.creatures
        @selected_creatures = @presenter.dex_list(creatures, filter_unseen: !@unseen_visible)
        symbol = @pokemon.db_symbol
        @index = @index.clamp(0, [@selected_creatures.size - 1, 0].max)
        @index = @selected_creatures.find_index { |creature| creature.db_symbol == symbol } || @index
        update_index
        refresh_seen_got
      end

      # When the search gets a new character
      # @param _full_text [String] current text in search
      # @param char [String] added char
      def search_add(_full_text, char)
        regex = Regexp.new(@searching + char, true)
        results = @search_pool.select { |creature| data_creature(creature.db_symbol).name =~ regex }
        if results.empty?
          char = '.'
          regex = Regexp.new(@searching + char, true)
          results = @search_pool.select { |creature| data_creature(creature.db_symbol).name =~ regex }
        end
        @selected_creatures = results
        @index = 0
        update_index
        @searching << char
      rescue RegexpError
        @searching << char
      end

      # When the search removes a character
      # @param _full_text [String] current text in search
      # @param _char [String] removed char
      def search_rem(_full_text, _char)
        @searching.chop!
        regex = Regexp.new(@searching, true)
        @selected_creatures = @search_pool.select { |creature| data_creature(creature.db_symbol).name =~ regex }
        @index = 0
        update_index
      rescue RegexpError
        0
      end
    end

    prepend DexSearch
  end
end
