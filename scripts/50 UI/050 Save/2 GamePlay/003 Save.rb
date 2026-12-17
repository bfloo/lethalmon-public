module GamePlay
  class Save < Load
    private

    def create_frame
      @frame = Sprite.new(@viewport)
      @frame.load('load/new/frame_load', :interface)
      @tt = UI::SpriteStack.new(@viewport)
      @tt.add_text(52 + 216, 5, 0, 16, text_get(25, 34), 2, 1, color: 32)
    end

    def button_texts
      [
        text_get(14, 4),
        nil,
        nil,
        text_get(25, 32)
      ]
    end
  end
end
