module UI
  module Movepool
    # Get the row delta from the UP / DOWN keys
    # @return [Integer] -1, 0 or 1
    def self.vertical_input
      return (Input.repeat?(:DOWN) ? 1 : 0) - (Input.repeat?(:UP) ? 1 : 0)
    end

    # UI part linking the category list to the move list
    class Browser
      # Create a new Browser
      # @param viewport [Viewport]
      # @param list_layout [Hash] layout of the MoveList
      # @param category_layout [Hash] layout of the CategoryList
      def initialize(viewport, list_layout:, category_layout:)
        @list = MoveList.new(viewport, list_layout)
        @category_list = CategoryList.new(viewport, category_layout)
        @categories = MovepoolDescriber::CATEGORIES.to_h { |category| [category, []] }
        @category_index = 0
      end

      # Set the creature described and show its first category with moves
      # @param db_symbol [Symbol]
      # @param form [Integer]
      def describe(db_symbol, form)
        @categories = MovepoolDescriber.entries_for(db_symbol, form)
        @category_list.counts = @categories
        first = MovepoolDescriber::CATEGORIES.index { |category| !@categories[category].empty? }
        show_category(first || 0)
      end

      # Tell if the creature has no move
      # @return [Boolean]
      def empty?
        return @categories.each_value.all?(&:empty?)
      end

      # Tell if the shown category has no move
      # @return [Boolean]
      def category_empty?
        return @categories[MovepoolDescriber::CATEGORIES[@category_index]].empty?
      end

      # Show the next or the previous category
      # @param direction [Integer] -1 or 1
      def step_category(direction)
        show_category((@category_index + direction) % MovepoolDescriber::CATEGORIES.size)
      end

      # Show a category
      # @param index [Integer]
      # @return [Boolean] if the category changed
      def show_category(index)
        changed = index != @category_index
        @category_index = index
        category = MovepoolDescriber::CATEGORIES[index]
        @category_list.index = index
        @list.show(@categories[category], MovepoolDescriber.labelled?(category))
        return changed
      end

      # Scroll the move list
      # @param delta [Integer] number of rows
      # @return [Boolean] if the list moved
      def scroll(delta)
        return @list.scroll(delta)
      end

      # Update the mouse interactions (category click and wheel)
      # @return [Boolean] if something changed
      def update_mouse
        if Mouse.trigger?(:LEFT) && (index = @category_list.index_at_mouse)
          return show_category(index)
        end
        return false if Mouse.wheel_delta == 0

        return scroll(-Mouse.wheel_delta)
      end

      # Set if the category cursor is shown
      # @param value [Boolean]
      def cursor_shown=(value)
        @category_list.cursor_shown = value
      end

      # Set the visibility of the UI
      # @param value [Boolean]
      def visible=(value)
        @list.visible = value
        @category_list.visible = value
      end

      # Dispose the UI
      def dispose
        @list.dispose
        @category_list.dispose
      end
    end

    # Module forwarding the Browser methods to @browser
    module BrowserHolder
      %i[describe step_category scroll update_mouse empty? category_empty? cursor_shown=].each do |name|
        define_method(name) { |*args| @browser.public_send(name, *args) }
      end
    end
  end
end
