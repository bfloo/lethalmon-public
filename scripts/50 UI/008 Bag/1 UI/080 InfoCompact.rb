module UI
  module Bag
    # Class that shows the minimal item info
    class InfoCompact < SpriteStack

    private

      # @return [ItemSprite]
      def create_icon
        add_sprite(4, 3, NO_INITIAL_IMAGE, type: ItemSprite).set_z(2)
      end

      # @return [Sprite]
      def create_cross
        add_sprite(41, 8, 'bag/num_x').set_z(2)
      end

      # @return [Text]
      def create_quantity_text
        text = add_text(46, 2, 0, 13, nil.to_s, color: 33)
        text.draw_shadow = false
        text.z = 2
        return text
      end

      # @return [Text]
      def create_name_text
        text = add_text(41, 16, 0, 13, nil.to_s, color: 32)
        text.draw_shadow = false
        text.z = 2
        return text
      end

      # @return [Text, nil]
      def create_price_text
        return nil if mode != :shop
        text = add_text(130, 4, 0, 13, nil.to_s, 2, color: 33)
        text.draw_shadow = false
        return text
      end
    end
  end
end