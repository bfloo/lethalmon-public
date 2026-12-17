module BattleUI
  class SkillChoice < GenericChoice
    include SkillChoiceAbstraction
    # Coordinate of each buttons
    remove_const :BUTTON_COORDINATE
    BUTTON_COORDINATE = [[15, 186], [190, 186], [15, 210], [190, 210]]
    class SubChoice < UI::SpriteStack
      # Action triggered when pressing B
      def action_b
        @move_description.hide
        @choice.show
        $game_system.se_play($data_system.cancel_se)
      end

      # Action triggered when pressing Y
      def action_y
        return $game_system.se_play($data_system.buzzer_se) unless @mega_button.visible

        @choice.mega_enabled = !@choice.mega_enabled
        @mega_button.refresh(@choice.mega_enabled)
        Audio.se_play('audio/se/Mega Confirm Button') if @choice.mega_enabled
      end

      # Graphics du bouton de Mega (Le bouton Description est mort)
      def create_special_buttons
        @descr_button = add_sprite(2, 165, NO_INITIAL_IMAGE, @scene, :descr, type: SpecialButton)
        @mega_button = add_sprite(128, 160, NO_INITIAL_IMAGE, @scene, :mega, type: SpecialButton)
      end
    end

    # Changement de l'opacité des boutons des attaques non sélectionné
    # Set the button opacity
    def update_button_opacity
      buttons.each_with_index do |button, index|
        next unless button.visible

        button.opacity = index == @index ? 255 : 230
      end
    end

    # Pour qu'il n'y ait qu'un décalage de 10 entre le bouton du choix d'attaque et le curseur.
    # Get the cursor offset_x
    # @return [Integer]
    def cursor_offset_x
      return super
    end

    # Pour cycler parfaitement entre les 4 choix d'attaque
    # Update the index if a key was pressed
    def update_key_index
      # Ne rien faire s'il n'y a aucun bouton visible
      return if @buttons.empty?

      # Récupère uniquement les boutons visibles
      visible_buttons = @buttons.each_with_index.select { |btn, _i| btn&.visible }.map(&:last)
      return if visible_buttons.empty?

      # Taille de ligne (2 pour une grille 2x2)
      row_size = 2
      max_index = @buttons.size - 1

      # Copie l'index actuel pour test
      new_index = @index

      if Input.repeat?(:UP)
        new_index -= row_size
      elsif Input.repeat?(:DOWN)
        new_index += row_size
      elsif Input.repeat?(:LEFT)
        new_index -= 1 if new_index % row_size > 0
      elsif Input.repeat?(:RIGHT)
        new_index += 1 if new_index % row_size < row_size - 1
      else
        return # Aucune direction pressée : rien à faire (évite de rejouer le SE en boucle au repos)
      end

      # Empêche d’aller hors de la liste ou sur un bouton invisible
      return unless new_index != @index && new_index.between?(0, max_index) && @buttons[new_index]&.visible

      @index = new_index
      update_button_opacity
    end

    class MoveButton < UI::SpriteStack
      private

      # Graphics et Texte de l'affichage des boutons des attaques du Pokémon
      def create_sprites
        # TODO: separate in methods
        @background = add_sprite(0, 0, 'battle/types', 1, each_data_type.size, type: SpriteSheet)
        @text = add_text(28, 9, 0, 16, :name, color: 10, type: UI::SymText)
      end
    end

    class SpecialButton < UI::SpriteStack
      # J'ai juste vidé ' Mega Evolution ' pour qu'il n'y ait pas de textes affichés.
      # Update the special button content
      # @param mega [Boolean]
      def refresh(mega = false)
        # @text.text = @type == :descr ? 'Description' : ''
        @background.load(mega ? 'battle/button_mega_activated' : 'battle/button_mega', :interface) if @type == :mega
      end

      private

      # Texte et KeyShortCut de l'affichage du bouton de Méga Évolution et du bouton Description
      def create_sprites
        # TODO: separate in methods
        return if @type == :descr

        @background = add_background(@type == :descr ? 'battle/button_x' : 'battle/button_mega')
        @text = add_text(23, @type == :descr ? 4 : 9, 0, 16, nil.to_s, color: 10)
        add_sprite(@type == :descr ? 3 : 26, @type == :descr ? 3 : 22, NO_INITIAL_IMAGE, @type == :descr ? :X : :Y, type: Android.android_ui_shortcut)
      end
    end

    class MoveInfo < UI::SpriteStack
      private

      # Graphics et Texte de l'affichage des PP d'une attaque
      def create_sprites
        @pp_background = add_sprite(139, 214, 'battle/pp_box', 1, 3, type: SpriteSheet)
        @pp_text = add_text(163, 218, 0, 16, :pp_text, 1, color: 10, type: UI::SymText)
      end
    end

    # Expose la possibilité d'oublier le slot d'attaque mémorisé (@last_indexes,
    # déjà présent côté vanilla) pour un Pokémon donné, typiquement à son switch out.
    module ChoiceMemory
      # @param pokemon [PFM::PokemonBattler]
      def forget_move_choice(pokemon)
        @last_indexes.delete(pokemon)
      end
    end

    prepend ChoiceMemory
  end
end
