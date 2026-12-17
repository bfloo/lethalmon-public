module UI
  # Module holding the shared components of the Evolutions page
  module Evolutions
    # UI part displaying one evolution: cursor, target icon, name and compact method
    # @note the selection is an arrow and not a filled bar: no selector of that width
    #   exists, and a runtime texture would leak since scenes only dispose viewports
    class Row < SpriteStack
      # Default width, the one of the Summary page
      WIDTH = 198
      # Height of a row, list step included
      HEIGHT = 28
      # Abscissa of the texts, after the icon
      TEXT_X = 50

      # @return [Integer] rank of the row on screen, not in the data
      attr_reader :position

      # Create a new row
      # @param viewport [Viewport]
      # @param x [Integer] top left corner of the list
      # @param y [Integer]
      # @param position [Integer] rank of the row on screen
      # @param width [Integer] narrower in the Pokedex
      def initialize(viewport, x, y, position, width = WIDTH)
        super(viewport, x, y + position * HEIGHT, default_cache: :interface)
        @position = position
        @width = width
        create_sprites
        self.selected = false
      end

      # Set the evolution shown, or empty the row
      # @param entry [EvolutionDescriber::Entry, nil]
      def data=(entry)
        @entry = entry
        if entry
          @icon.data = entry.display_creature
          @name.text = entry.name
          @label.text = entry.short_label
        end
        refresh_visibility
      end

      # @param value [Boolean]
      def selected=(value)
        @selected = value
        refresh_visibility
      end

      # Update the icon animation
      def update
        @icon.update
      end

      # Tell if the mouse is over a row that has content
      # @note the cursor doubles as the hover area, Text#simple_mouse_in? relies on
      #   the declared size and not on the drawn text
      # @return [Boolean]
      def mouse_in?
        return false if @entry.nil? || @shown == false

        return @cursor.simple_mouse_in?
      end

      # Change the visibility of the UI
      # @param value [Boolean]
      def visible=(value)
        @shown = value
        super
        refresh_visibility
      end

      private

      # Apply the real visibility, crossing page state, content and selection
      def refresh_visibility
        shown = @shown != false && !@entry.nil?
        @stack.each { |sprite| sprite.visible = shown }
        @cursor.visible = shown && @selected
      end

      def create_sprites
        @cursor = create_text(0, 6, @width, EvolutionDescriber.text(EvolutionDescriber::LIST_CURSOR), 0, 32)
        @cursor.height = HEIGHT if @cursor.respond_to?(:height=)
        # auto_align would recenter the icon on its origin, it is laid flat to keep
        # the list grid
        @icon = add_sprite(14, -2, NO_INITIAL_IMAGE, false, type: PokemonIconSprite)
        # Name and method on two levels, in one column « Chipped Pot » would be cut
        text_width = @width - TEXT_X - 4
        @name = create_text(TEXT_X, 0, text_width, nil.to_s, 0, 32)
        with_font(20) { @label = create_text(TEXT_X, 15, text_width, nil.to_s, 0, 33) }
      end

      # @return [Text]
      def create_text(x, y, width, content, align, color)
        text = add_text(x, y, width, 16, content, align, color: color)
        text.draw_shadow = false
        return text
      end
    end
  end
end
