module UI
  module Options
    # Button UI element
    class Button < SpriteStack
      remove_const :OPTION_BASE_X
      # Base X of each options
      OPTION_BASE_X = 5

      # Create a new Option Button
      # @param viewport [Viewport]
      # @param index [Integer] index of the option in the order
      # @param option [GamePlay::Options::Helper]
      def initialize(viewport, index, option)
        super(viewport, OPTION_BASE_X, OPTION_OFFSET_Y * index)
        @option = option
        @value = option.current_value
        @option_background = add_background('options/option')
        @option_name = add_text(9, 3, 115, 16, @option.name, 1, outlinesize = 1, color: 32)
        @option_value = add_text(15, 19, 109, 16, value_text, 1, color: 33)
        @option_value.draw_shadow = false
      end
    end
  end
end