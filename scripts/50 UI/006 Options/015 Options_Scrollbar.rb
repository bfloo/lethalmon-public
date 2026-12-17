module GamePlay
  class Options
    # X position of the scrollbar track sprite (right of the button_viewport)
    SCROLLBAR_X = 307
    # Y position of the scrollbar track sprite (aligned with button_viewport top)
    SCROLLBAR_Y = 45
    # Y position of the scrollbar button at the top of its range
    SCROLLBUT_Y_MIN = 50
    # Y position of the scrollbar button at the bottom of its range
    SCROLLBUT_Y_MAX = 191
  end

  # Scrollbar and mouse wheel of an options menu, shared by the game Options and the Randomizer options
  # (030 Randomizer_Options). Uses @viewport, @index, @max_index, @description, #current_option and
  # the MAX_BUTTON_SHOWN constant of the scene.
  module OptionsScrollbar
    # Override: handle mouse wheel input in addition to existing inputs
    def update_inputs
      return super if Mouse.wheel == 0

      new_index = (@index - Mouse.wheel).clamp(0, @max_index)
      if new_index != @index
        @index = new_index
        play_cursor_se
        update_list
        @description.data = current_option
      end
      Mouse.wheel = 0
      return false
    end

    private

    # Override: add scrollbar creation after all other graphics are built
    # We hook into create_frame (last method called in create_graphics) to ensure
    # @viewport and @max_index are both available
    def create_frame
      super
      create_scroll_bar
    end

    # Create the scrollbar track and button sprites
    def create_scroll_bar
      @scrollbar = Sprite.new(@viewport)
      @scrollbar.set_bitmap('options/scroll', :interface)
      @scrollbar.set_position(Options::SCROLLBAR_X, Options::SCROLLBAR_Y)

      @scrollbut = Sprite.new(@viewport)
      @scrollbut.set_bitmap('options/but_scroll', :interface)
      @scrollbut.set_position(Options::SCROLLBAR_X - 1, Options::SCROLLBUT_Y_MIN)

      # Hide scrollbar when there are 4 options or fewer (no scroll needed)
      update_scrollbar_visibility
    end

    # Override: update scrollbar button position alongside the existing list update
    def update_list
      super
      update_scrollbar_visibility
      update_scrollbut_position
    end

    # Show or hide the scrollbar depending on whether scrolling is needed
    def update_scrollbar_visibility
      scrollable = @max_index >= self.class::MAX_BUTTON_SHOWN
      @scrollbar.visible = scrollable
      @scrollbut.visible = scrollable
    end

    # Move the scrollbar button to reflect the current index
    def update_scrollbut_position
      return unless @scrollbut.visible
      return if @max_index < self.class::MAX_BUTTON_SHOWN

      range = Options::SCROLLBUT_Y_MAX - Options::SCROLLBUT_Y_MIN
      @scrollbut.y = Options::SCROLLBUT_Y_MIN + (range * @index / @max_index).round
    end
  end

  Options.prepend(OptionsScrollbar)
end
