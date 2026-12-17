module GamePlay
  class GameConfig < BaseCleanUpdate::FrameBalanced
    # UI composition managing all GameConfig visual elements
    class Composition
      # @param viewport [Viewport]
      # @param config [Hash<Symbol, Option>] option instances
      # @param order [Array<Symbol>] visible option keys
      # @param button_texts [Array<String, nil>] control button labels
      def initialize(viewport, config, order, button_texts)
        @config = config
        @order = order
        @index = 0
        create_graphics(viewport, button_texts)
      end

      # Dispose the button viewport and its children (main viewport is handled by the scene)
      def dispose
        @button_viewport.dispose
      end

      # Update animations each frame
      def update
        @base_ui.update_background_animation
        @arrow.update
      end

      # @return [Symbol] the key of the currently selected option
      def current_key
        return @order[@index]
      end

      # Move cursor to the previous option
      # @return [Boolean] true if the index changed
      def select_previous
        return false if @index <= 0

        @index -= 1
        refresh_selection
        return true
      end

      # Move cursor to the next option
      # @return [Boolean] true if the index changed
      def select_next
        return false if @index >= @max_index

        @index += 1
        refresh_selection
        return true
      end

      # Change the current option's value in a given direction
      # @param direction [Symbol] :next or :prev
      # @return [Boolean] true if the value changed
      def change_value(direction)
        option = current_option
        new_value = direction == :next ? option.next_value : option.prev_value
        return false if new_value == option.current_value

        option.update_value(new_value)
        @buttons[@index].value = new_value
        @description.data = option
        return true
      end

      # Rebuild buttons and arrow for a new option order
      # @param order [Array<Symbol>]
      def rebuild(order)
        @order = order
        @buttons.each(&:dispose)
        @arrow.dispose
        create_buttons
        @index = @index.clamp(0, @max_index)
        refresh_selection
      end

      private

      def current_option
        return @config[@order[@index]]
      end

      def refresh_selection
        update_list
        @description.data = current_option
      end

      # Viewport.new : viewport.rect contient déjà le décalage global que Viewport.create rajouterait
      def create_button_viewport(viewport)
        rect = viewport.rect
        Viewport.new(rect.x + 170, rect.y + 45, 156, 156, 10_000)
      end

      def create_graphics(viewport, button_texts)
        @base_ui = UI::GameConfig.new(viewport, button_texts)
        @button_viewport = create_button_viewport(viewport)
        @description = UI::Options::Description.new(viewport)
        @description.data = current_option
        create_buttons
        @frame = Sprite.new(viewport).load('options/frame_load', :interface)
        @text = UI::SpriteStack.new(viewport)
        @text.add_text(238, 5, 0, 16, text_get(42, 0), 1, 1, color: 32)
      end

      def create_buttons
        @buttons = @order.map.with_index do |symbol, index|
          next UI::Options::Button.new(@button_viewport, index, @config[symbol])
        end
        @arrow = UI::Options::Arrow.new(@button_viewport)
        @arrow.oy -= button_height / 2
        @max_index = @buttons.size - 1
      end

      def button_height
        first_button = @buttons.first
        return 0 unless first_button

        return first_button.stack.first.height
      end

      def update_list
        @arrow.y = @buttons[@index].stack.first.y
        @button_viewport.oy = 0
        return unless (@max_index + 1) > MAX_BUTTON_SHOWN
        return if @index < MAX_BUTTON_SHOWN / 2

        offset_y = (@index - MAX_BUTTON_SHOWN / 2 + 1).clamp(0, @buttons.size - MAX_BUTTON_SHOWN)
        @button_viewport.oy = offset_y * UI::Options::Button::OPTION_OFFSET_Y
      end
    end
  end
end
