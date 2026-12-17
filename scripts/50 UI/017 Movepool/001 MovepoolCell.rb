module UI
  # Module holding the UI parts of the learnable moves
  module Movepool
    # UI part displaying a move: level or tech item, type and name
    class Cell < SpriteStack
      # Width of the level / tech item column
      LABEL_WIDTH = 24
      # Width of the type column
      ICON_WIDTH = 34

      # Create a new Cell
      # @param viewport [Viewport]
      # @param x [Integer]
      # @param y [Integer]
      # @param width [Integer]
      def initialize(viewport, x, y, width)
        super(viewport, x, y, default_cache: :interface)
        @width = width
        @label = create_text(LABEL_WIDTH, 2, 32)
        @type = add_sprite(0, 1, NO_INITIAL_IMAGE, type: TypeSprite)
        @name = create_text(0, 0, 33)
        @shown = true
        show(nil, false)
      end

      # Set the move shown
      # @param entry [MovepoolDescriber::Entry, nil]
      # @param labelled [Boolean] if the level / tech item column is shown
      def show(entry, labelled)
        @entry = entry
        layout(labelled)
        if entry
          @type.data = entry
          @label.text = entry.label
          @name.text = fit(entry.name, @name.width)
        end
        refresh_visibility
      end

      # Set the visibility of the UI
      # @param value [Boolean]
      def visible=(value)
        @shown = value
        refresh_visibility
      end

      private

      # Place the type and the name according to the label column
      # @param labelled [Boolean]
      def layout(labelled)
        return if labelled == @labelled

        icon_x = labelled ? LABEL_WIDTH + 2 : 0
        @type.x = @x + icon_x
        @name.x = @x + icon_x + ICON_WIDTH
        @name.width = @width - icon_x - ICON_WIDTH
        @labelled = labelled
      end

      # Shorten a name that does not fit in the given width
      # @param name [String]
      # @param width [Integer]
      # @return [String]
      def fit(name, width)
        return name if @name.text_width(name) <= width

        ellipsis = MovepoolDescriber.text(MovepoolDescriber::ELLIPSIS)
        shortened = name.dup
        shortened.chop! while shortened.size > 1 && @name.text_width(shortened.rstrip + ellipsis) > width
        return shortened.rstrip + ellipsis
      end

      # Update the visibility of the sprites
      def refresh_visibility
        shown = @shown && !@entry.nil?
        @type.visible = shown
        @name.visible = shown
        @label.visible = shown && @labelled
      end

      # Create a text without shadow
      # @return [Text]
      def create_text(width, align, color)
        text = add_text(0, 0, width, 16, nil.to_s, align, color: color)
        text.draw_shadow = false
        return text
      end
    end
  end
end
