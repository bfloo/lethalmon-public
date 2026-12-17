module GamePlay
  class Dex
    # Le créneau laissé par la carte du monde accueille la bascule shiny : la
    # fiche montre la forme chromatique des seules formes obtenues ainsi.
    module ShinyButton
      # Colonne du bouton A dans la barre de contrôles.
      SHINY_BUTTON_INDEX = 0
      # Identifiant du libellé dans le fichier de textes 9000.
      SHINY_BUTTON_TEXT_ID = 172

      private

      # Action triggered when A is pressed
      def action_a
        return super unless info_state?
        return unless shiny_available?

        play_decision_se
        @show_shiny = !@show_shiny
        @pokemon.shiny = @show_shiny
        refresh_face
      end

      # Open the next panel for the current creature.
      # Plafonne la progression à la fiche, l'écran suivant ayant été retiré.
      def advance_state
        return if @state >= STATE_INFO

        super
      end

      # Get the button text for the generic UI.
      # Le créneau de la carte du monde part masqué : seule une forme obtenue en
      # shiny le fait apparaître, via `refresh_shiny_button`.
      # @return [Array<Array<String>>]
      def button_texts
        texts = super
        texts[STATE_INFO][SHINY_BUTTON_INDEX] = nil
        return texts
      end

      # Change the state of the Interface
      # @param state [Integer] the id of the state
      def change_state(state)
        reset_shiny_display
        super
        refresh_shiny_button
      end

      # Apply a form/gender selection and refresh the info view
      # @param selection [Hash] a { form:, gender: } entry from Presenter#form_options
      def apply_form_selection(selection)
        # Même raison que `Presenter#force_displayed_form` : passer par `form=`
        # ferait recalibrer la forme et rendrait le mode Zen inatteignable.
        @pokemon.instance_variable_set(:@form, selection[:form])
        @pokemon.gender = selection[:gender]
        change_state(STATE_INFO)
      end

      # Toute nouvelle forme ou créature affichée repart en couleurs normales.
      def reset_shiny_display
        @show_shiny = false
        @pokemon.shiny = false if @pokemon
      end

      # @return [Boolean] vrai si la forme affichée a été obtenue en shiny
      def shiny_available?
        return false unless @pokemon

        return @presenter.shiny_caught?(@pokemon)
      end

      # Affiche ou masque le bouton selon la forme courante. Ne touche à la
      # colonne que sur la fiche : ailleurs elle porte un autre libellé.
      def refresh_shiny_button
        return unless info_state?

        texts = @base_ui.button_texts.dup
        texts[SHINY_BUTTON_INDEX] = shiny_available? ? ext_text(9000, SHINY_BUTTON_TEXT_ID) : nil
        @base_ui.button_texts = texts
      end
    end

    prepend ShinyButton
  end
end
