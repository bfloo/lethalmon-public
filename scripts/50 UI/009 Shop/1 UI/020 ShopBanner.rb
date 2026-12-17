module UI
  module Shop
    # Banner sprite for the shop
    class ShopBanner < Sprite
      remove_const :FILENAME
      # Base name of the banner (without language modifier)
      FILENAME = 'shop/overlay'

      # Initialize the graphism for the shop banner
      # @param viewport [Viewport] viewport in which the Sprite will be displayed
      def initialize(viewport)
        super(viewport)
        set_bitmap(FILENAME, :interface)
        @text = UI::SpriteStack.new(viewport)
        @text.add_text(239, 5, 0, 16, text_get(22, 200), 1, 1, color: 32)
        @text.z = 33
        set_z(4)
      end
    end
  end
end