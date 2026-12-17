module GamePlay
  # Scene responsive of showing the shortcut menu
  class Shortcut < BaseCleanUpdate::FrameBalanced
    private

    def create_graphics
      create_viewport
      create_background
      create_base_ui
      create_elements
      create_frame
    end

    def create_frame
      @frame_bg = UI::SpriteStack.new(viewport)
      @frame_bg.add_background('mystery_gift/overlay_')
      @frame_txt = UI::SpriteStack.new(viewport)
      @frame_txt.add_text(239, 5, 0, 16, ext_text(8998, 16), 1, 1, color: 32).draw_shadow = false
    end

    # Create the base UI of the slot machine
    def create_base_ui
      @base_ui = UI::TCard.new(@viewport, button_texts)
      @base_ui.background.visible = false
    end
  end
end

GamePlay.shortcut_class = GamePlay::Shortcut
