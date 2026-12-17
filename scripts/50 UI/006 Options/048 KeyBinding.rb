module GamePlay
  # Class that show the KeyBinding UI and allow to change it
  class KeyBinding < BaseCleanUpdate::FrameBalanced

    private

    # Create the base ui
    def create_base_ui
      @base_ui = UI::SummaryUI.new(@viewport, button_texts, KEYS)
    end

    # Create the overlay sprite
    def create_overlay
      @overlay = Sprite.new(@viewport).set_bitmap('key_binding/frame_load_', :interface)
      @text = UI::SpriteStack.new(@viewport)
      @text.add_text(239, 5, 0, 16, text_get(42, 70), 1, 1, color: 32)
    end
  end
end
