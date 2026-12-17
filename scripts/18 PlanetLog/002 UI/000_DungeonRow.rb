module UI
  module PlanetLog
    # Single dungeon row slot displaying a background spritesheet, planet sprite, and dungeon name.
    # Acts as a fixed-position display slot that gets refreshed with different dungeon
    # data when scrolling.
    class DungeonRow < SpriteStack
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

      # Update the displayed dungeon name and planet sprite for a given dungeon hash
      # @param dungeon [Hash] hash with at least :name and :id keys, e.g. { name: "1-DJ1a", id: 23, ... }
      def refresh(dungeon)
        @planet_sprite.load("planet_log/planet_#{dungeon[:id]}", :interface)
        @name_text.text = Dungeon.display_name(dungeon)
      end

      private

      def create_row_graphics

        # Planet sprite (left of text, bitmap set in refresh)
        @planet_sprite = add_sprite(0, 0, NO_INITIAL_IMAGE)

        # Background spritesheet (normal | selected, side by side)
        # Reuses the same biome_row asset — swap for a dedicated asset if needed
        @background = add_sprite(0, 0, 'planet_log/biome_row')
        @background.set_rect_div(0, 0, 2, 1)



        # Dungeon name (centered in remaining space after planet sprite)
        # Adjust PLANET_SPRITE_WIDTH in Constants.rb to tweak the layout
        @name_text = add_text(0, 4, 288, 20, '', 1, nil, color: 10)
      end
    end
  end
end