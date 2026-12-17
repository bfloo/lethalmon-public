module GamePlay
  class Load < BaseCleanUpdate
    def create_base_ui
      @base_ui = UI::SaveBase.new(@viewport, button_texts)
      @base_ui.ctrl
    end

    def button_texts
      [
        nil,
        nil,
        text_get(25, 30),
        text_get(25, 32)
      ]
    end

    def create_frame
      @frame = Sprite.new(@viewport)
      @frame.load('load/new/frame_load', :interface)
      @tt = UI::SpriteStack.new(@viewport)
      @tt.add_text(52 + 216, 5, 0, 16, text_get(25, 33), 2, 1, color: 32)
    end
  end
end
