module UI
  module PlanetTicket
    # Single biome row slot displaying a background spritesheet and biome name.
    # Acts as a fixed-position display slot that gets refreshed with different biome data when scrolling.
    class BiomeRow < SpriteStack
      # @param viewport [Viewport]
      # @param x [Integer] base x position
      # @param y [Integer] base y position
      def initialize(viewport, x, y)
        super(viewport, x, y, default_cache: :interface)
        create_row_graphics
        self.selected = false
      end

      # Check if the mouse is hovering this row
      # @return [Boolean]
      def hovered?
        return @background.simple_mouse_in?
      end

      # Toggle visual selection state
      # @param value [Boolean]
      def selected=(value)
        @selected = value
        @background.set_rect_div(value ? 1 : 0, 0, 2, 1)
      end

      # Update the displayed biome name and planet sprite for a given biome index
      # @param biome_index [Integer] index 0-6 in ENVIRONMENTS
      def refresh(biome_index)
        biome_key = ENVIRONMENTS[biome_index]
        @planet_sprite.load("planet_ticket/planet_#{biome_key}", :interface)
        @name_text.text = ext_text(TEXT_FILE_ID, BIOME_NAME_BASE_ID + biome_index)
      end

      private

      # Width of the planet sprite assets (47x28)
      PLANET_SPRITE_WIDTH = 47

      def create_row_graphics
        # Background spritesheet (normal | selected, side by side)
        @background = add_sprite(0, 0, 'planet_ticket/biome_row')
        @background.set_rect_div(0, 0, 2, 1)

        # Planet sprite (left of text, bitmap set in refresh)
        @planet_sprite = add_sprite(0, 0, NO_INITIAL_IMAGE)

        # Biome name (centered in remaining space after planet sprite)
        @name_text = add_text(PLANET_SPRITE_WIDTH, 4, BIOME_ROW_WIDTH - PLANET_SPRITE_WIDTH, 20, '', 1, nil, color: 10)
      end
    end
  end
end
