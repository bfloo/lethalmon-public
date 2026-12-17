module GamePlay
  class Bag
    include UI::Bag
    # Create the frame
    def create_frame
      @frame = Sprite.new(@viewport).set_bitmap('bag/overlay', :interface)
      @text = UI::SpriteStack.new(@viewport)
      @text.add_text(239, 5, 0, 16, text_get(22, 200), 1, 1, color: 32)
      @frame.set_z(32)
      @text.z = 33
    end

    # Create the base ui
    def create_base_ui
      @base_ui = UI::OptionsUI.new(@viewport, button_texts)
    end
  end
end