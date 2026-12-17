module UI
  module Bag
    # Class that shows the full item info (descr)
    class InfoWide < SpriteStack

      private


      # @return [ItemSprite]
      def create_icon
        add_sprite(0, 5, NO_INITIAL_IMAGE, type: ItemSprite).set_z(5)
      end

      # @return [Sprite]
      def create_cross
        add_sprite(36, 9, 'bag/num_x').set_z(5)
      end

      # @return [Text]
      def create_quantity_text
        text = add_text(43, 3, 0, 13, nil.to_s, color: 32)
        text.draw_shadow = false
        text.z = 5
        return text
      end

      # @return [Text]
      def create_name_text
        text = add_text(36, 17, 0, 13, nil.to_s, color: 32)
        text.draw_shadow = false
        text.z = 5
        return text
      end

      # @return [Text]
      def create_descr_text
        text = add_text(3, 39, 151, 16, nil.to_s, color: 33)
        text.draw_shadow = false
        text.z = 5
        return text
      end
    end
  end
end
