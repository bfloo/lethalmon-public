module UI
  module Movepool
    # UI part displaying the moves of a category
    class MoveList < SpriteStack
      # Name of the scroll arrows
      ARROW_UP = 'summary/arrow_up'
      ARROW_DOWN = 'summary/arrow_down'

      # Create a new MoveList
      # @param viewport [Viewport]
      # @param layout [Hash] x, y, columns, rows, column_step, row_step, cell_width,
      #   empty: [x, y, width], arrow_x, arrow_up_y, arrow_down_y
      def initialize(viewport, layout)
        super(viewport, 0, 0, default_cache: :interface)
        @columns = layout[:columns]
        @rows = layout[:rows]
        @cells = Array.new(@rows * @columns) do |index|
          x = layout[:x] + (index % @columns) * layout[:column_step]
          y = layout[:y] + (index / @columns) * layout[:row_step]
          Cell.new(viewport, x, y, layout[:cell_width])
        end
        create_empty_text(*layout[:empty])
        @arrow_up = add_sprite(layout[:arrow_x], layout[:arrow_up_y], ARROW_UP)
        @arrow_down = add_sprite(layout[:arrow_x], layout[:arrow_down_y], ARROW_DOWN)
        @entries = []
        @row_offset = 0
        @labelled = false
        @shown = true
      end

      # Show the moves of a category from the first row
      # @param entries [Array<MovepoolDescriber::Entry>]
      # @param labelled [Boolean] if the level / tech item column is shown
      def show(entries, labelled)
        @entries = entries
        @labelled = labelled
        @row_offset = 0
        refresh
      end

      # Scroll the list
      # @param delta [Integer] number of rows
      # @return [Boolean] if the list moved
      def scroll(delta)
        offset = (@row_offset + delta).clamp(0, max_row_offset)
        return false if offset == @row_offset

        @row_offset = offset
        refresh
        return true
      end

      # Set the visibility of the UI
      # @param value [Boolean]
      def visible=(value)
        @shown = value
        @cells.each { |cell| cell.visible = value }
        refresh_markers
      end

      # Dispose the cells and the list
      def dispose
        @cells.each(&:dispose)
        super
      end

      private

      # Get the last possible row offset
      # @return [Integer]
      def max_row_offset
        rows = (@entries.size + @columns - 1) / @columns
        return [rows - @rows, 0].max
      end

      # Update the cells
      def refresh
        first = @row_offset * @columns
        @cells.each_with_index { |cell, index| cell.show(@entries[first + index], @labelled) }
        refresh_markers
      end

      # Update the empty text and the scroll arrows
      def refresh_markers
        @empty_text.visible = @shown && @entries.empty?
        @arrow_up.visible = @shown && @row_offset > 0
        @arrow_down.visible = @shown && @row_offset < max_row_offset
      end

      # Create the text shown when the category is empty
      def create_empty_text(x, y, width)
        @empty_text = add_text(x, y, width, 16, MovepoolDescriber.text(MovepoolDescriber::EMPTY), 1, color: 33)
        @empty_text.draw_shadow = false
      end
    end
  end
end
