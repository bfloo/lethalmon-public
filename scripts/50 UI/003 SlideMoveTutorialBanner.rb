module UI
  # Bandeau de tuto affiché en haut de l'écran, sur le même gabarit que le bandeau de ramassage
  # (UI::PickupBanner) : les touches LEFT/RIGHT (Android.android_ui_shortcut) encadrent le texte
  # au lieu d'une icône d'objet.
  class SlideMoveTutorialBanner < PickupBanner
    # @return [Integer] largeur/hauteur d'une touche dessinée par Android.android_ui_shortcut (16x16)
    KEY_SIZE = 16
    # @return [Float] durée d'affichage à pleine opacité (plus long que le ramassage : le joueur
    #   doit avoir le temps de lire puis d'essayer la manip pendant l'affichage)
    HOLD_DURATION = 3.5
    INPUT_ICON = 12

    private

    # @param text [String]
    # @param _item [nil] non utilisé, la superclasse appelle create_sprites(text, item)
    # @return [void]
    def create_sprites(text, _item)
      create_background
      label = add_text(0, TEXT_Y, banner_width, TEXT_HEIGHT, text, TEXT_ALIGN, color: TEXT_COLOR)
      create_keys(label.text_width(text))
      self.opacity = 0
    end

    # Colle une touche LEFT et une touche RIGHT de part et d'autre du libellé centré.
    #
    # @param text_width [Integer] largeur rendue du libellé
    # @return [void]
    def create_keys(text_width)
      half_width = text_width / 2
      add_sprite(banner_width / 2 - half_width - ICON_GAP - KEY_SIZE, INPUT_ICON, NO_INITIAL_IMAGE, :LEFT, type: Android.android_ui_shortcut)
      add_sprite(banner_width / 2 + half_width + ICON_GAP, INPUT_ICON, NO_INITIAL_IMAGE, :RIGHT, type: Android.android_ui_shortcut)
    end

    # Repris de PickupBanner#create_animation : la constante HOLD_DURATION se résout par portée
    # lexicale, pas par la classe de l'instance, donc la surcharge ci-dessus n'aurait aucun effet
    # sans réécrire aussi la méthode qui la lit.
    # @return [void]
    def create_animation
      @animation = Yuki::Animation.wait_signal { $game_temp.transition_processing == false }
      @animation.play_before(Yuki::Animation.opacity_change(FADE_IN_DURATION, self, 0, 255))
      @animation.play_before(Yuki::Animation.wait(HOLD_DURATION))
      @animation.play_before(Yuki::Animation.opacity_change(FADE_OUT_DURATION, self, 255, 0))
      @animation.start
    end
  end
end
