module UI
  class ZoneViewerEntry < SpriteStack
    COLS = 4
    ICON_SPACING_X = 41
    ICON_SPACING_Y = 39

    def initialize(viewport, index)
      col = index % COLS
      row = index / COLS
      y_offset = col == COLS - 1 ? 1 : 0
      super(viewport, 8 + col * ICON_SPACING_X, 8 + row * ICON_SPACING_Y + y_offset)
      create_sprites
    end

    def data=(pokemon)
      super
      @icon.data = pokemon
    end

    private

    def create_sprites
      @icon = add_sprite(91, 93, NO_INITIAL_IMAGE, type: PokemonIconSprite)
    end
  end
end