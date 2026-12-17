module UI
  # Bandeau transitoire affiché en haut de l'écran pour signaler un ramassage, sans interrompre
  # le jeu — contrairement au message classique, qui bloque et coupe la glissade.
  #
  # Le fond est un dégradé vertical vers le noir, opaque en haut de l'écran et transparent en bas,
  # qui sert de boîte de texte dynamique par-dessus la map.
  class PickupBanner < SpriteStack
    # @return [Integer] hauteur du bandeau, en pixels écran
    HEIGHT = 40
    # @return [Integer] opacité du dégradé tout en haut de l'écran (0-255)
    TOP_ALPHA = 210
    # @return [Integer] espace laissé entre l'icône et le début du libellé
    ICON_GAP = 4
    # @return [Integer] position verticale de l'icône
    ICON_Y = 6
    # @return [Integer] position verticale du texte
    TEXT_Y = 10
    # @return [Integer] hauteur de la zone de texte
    TEXT_HEIGHT = 22
    # @return [Integer] alignement centré de add_text
    TEXT_ALIGN = 1
    # @return [Integer] couleur du libellé
    TEXT_COLOR = 9
    # @return [Float] durée d'apparition, en secondes
    FADE_IN_DURATION = 0.2
    # @return [Float] durée d'affichage à pleine opacité
    HOLD_DURATION = 2.0
    # @return [Float] durée de disparition
    FADE_OUT_DURATION = 0.5

    # @param viewport [Viewport]
    # @param text [String] libellé affiché (nom de l'objet et quantité, nombre de pas...)
    # @param item [Symbol, nil] db_symbol de l'objet dont afficher l'icône
    def initialize(viewport, text, item = nil)
      super(viewport)
      create_sprites(text, item)
    end

    # Met à jour l'animation du bandeau
    # @return [void]
    def update
      return if Graphics.frozen?

      create_animation unless @animation
      @animation.update
    end

    # Le bandeau a-t-il fini de jouer ? (le spriteset le dispose alors)
    # @return [Boolean]
    def done?
      return false if Graphics.frozen?
      return true unless @animation

      return @animation.done?
    end

    # Le dégradé est construit à la volée et ne vient donc d'aucun cache : c'est à nous de le
    # libérer, contrairement aux bitmaps chargés par add_sprite.
    # @return [void]
    def dispose
      super
      @gradient&.dispose
      @gradient = nil
    end

    private

    # @param text [String]
    # @param item [Symbol, nil]
    # @return [void]
    def create_sprites(text, item)
      create_background
      label = add_text(0, TEXT_Y, banner_width, TEXT_HEIGHT, text, TEXT_ALIGN, color: TEXT_COLOR)
      create_icon(item, label.text_width(text)) if item
      self.opacity = 0
    end

    # Largeur du conteneur dans lequel on dessine, plutôt que la résolution globale.
    # @return [Integer]
    def banner_width
      return @viewport.rect.width
    end

    # Dégradé vertical noir, opaque en haut et transparent en bas.
    # @return [void]
    def create_background
      width = banner_width
      @gradient = Texture.new(width, HEIGHT)
      image = Image.new(width, HEIGHT)
      HEIGHT.times do |y|
        image.fill_rect(0, y, width, 1, Color.new(0, 0, 0, gradient_alpha(y)))
      end
      image.copy_to_bitmap(@gradient)
      image.dispose
      add_sprite(0, 0, NO_INITIAL_IMAGE).bitmap = @gradient
    end

    # @param y [Integer] ligne du dégradé
    # @return [Integer] opacité de cette ligne
    def gradient_alpha(y)
      return (TOP_ALPHA * (1.0 - y.to_f / HEIGHT)).round
    end

    # Colle l'icône juste à gauche du libellé, qui est centré : sa largeur réelle est donc
    # nécessaire pour savoir où le texte commence.
    #
    # @param item [Symbol]
    # @param text_width [Integer] largeur rendue du libellé
    # @return [void]
    def create_icon(item, text_width)
      icon = add_sprite(0, ICON_Y, NO_INITIAL_IMAGE, type: ItemSprite)
      icon.data = item
      icon.x = (banner_width - text_width) / 2 - ICON_GAP - icon.bitmap.width
    end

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
