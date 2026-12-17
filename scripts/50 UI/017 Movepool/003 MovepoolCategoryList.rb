module UI
  module Movepool
    # UI part displaying the categories and their number of moves
    class CategoryList < SpriteStack
      # X offset of the category name
      NAME_X = 10
      # Color of the selected category
      SELECTED_COLOR = 32
      # Color of the other categories
      COLOR = 33

      # Create a new CategoryList
      # @param viewport [Viewport]
      # @param layout [Hash] x, rows_y (y of each category), width
      def initialize(viewport, layout)
        super(viewport, 0, 0, default_cache: :interface)
        x = layout[:x]
        width = layout[:width]
        @rows = MovepoolDescriber::CATEGORIES.each_with_index.map do |category, index|
          create_row(category, x, layout[:rows_y][index], width)
        end
        @index = 0
        @shown = true
        @cursor_shown = true
      end

      # Set if the cursor is shown
      # @param value [Boolean]
      def cursor_shown=(value)
        @cursor_shown = value
        refresh
      end

      # Set the number of moves of each category
      # @param categories [Hash{Symbol => Array}]
      def counts=(categories)
        MovepoolDescriber::CATEGORIES.each_with_index do |category, index|
          @rows[index][:count].text = categories[category].size.to_s
        end
      end

      # Set the index of the selected category
      # @param value [Integer]
      def index=(value)
        @index = value
        refresh
      end

      # Get the index of the category under the mouse
      # @return [Integer, nil]
      def index_at_mouse
        return nil unless @shown

        return @rows.index { |row| row[:name].simple_mouse_in? || row[:count].simple_mouse_in? }
      end

      # Set the visibility of the UI
      # @param value [Boolean]
      def visible=(value)
        @shown = value
        refresh
      end

      private

      # Create the texts of a category
      # @return [Hash]
      def create_row(category, x, y, width)
        return {
          cursor: create_text(x, y, NAME_X, MovepoolDescriber.text(MovepoolDescriber::LIST_CURSOR), 0),
          name: create_text(x + NAME_X, y, width - NAME_X, MovepoolDescriber.category_name(category), 0),
          count: create_text(x + NAME_X, y, width - NAME_X, nil.to_s, 2)
        }
      end

      # Update the color and the visibility of the categories
      def refresh
        @rows.each_with_index do |row, index|
          selected = index == @index
          color = selected ? SELECTED_COLOR : COLOR
          row[:name].load_color(color)
          row[:count].load_color(color)
          row.each_value { |text| text.draw_shadow = false }
          row[:name].visible = row[:count].visible = @shown
          row[:cursor].visible = @shown && @cursor_shown && selected
        end
      end

      # Create a text without shadow
      # @return [Text]
      def create_text(x, y, width, content, align)
        text = add_text(x, y, width, 16, content, align, color: COLOR)
        text.draw_shadow = false
        return text
      end
    end
  end
end
