module UI
  module Shop
    # Window displaying the money amount
    class MoneyWindow < SpriteStack
      remove_const :COORD_X
      remove_const :COORD_Y
      # X coordinate of the money window
      COORD_X = 2
      # Y coordinate of the money window
      COORD_Y = 0

      # Initializing the money window graphics and texts
      # @param viewport [Viewport] viewport in which the SpriteStack will be displayed
      def initialize(viewport)
        super(viewport, COORD_X, COORD_Y)
        @money_window = add_background('shop/money_window')
        @money_text = add_text(13, 7, 34, 11, "#{parse_text(11, 6)} :", 1, 1, color: 32)
        @money_quantity = add_text(59, 8, 66, 9, nil.to_s, 1, 1, color: 33)
        @money_quantity.draw_shadow = false
        self.z = 4
      end
    end
  end
end
