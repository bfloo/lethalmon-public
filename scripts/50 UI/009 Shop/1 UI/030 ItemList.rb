module UI
  module Shop
    # List of items in the UI
    class ItemList < Array
      remove_const :BASE_X
      remove_const :BASE_Y
      # Base X coordinate
      BASE_X = 108
      # Base Y coordinate
      BASE_Y = 31

      # Button for an item in the list
      class ListButton < SpriteStack
        # @return [Integer] Index of the button in the list
        attr_accessor :index

        # Create a new Item sell button
        # @param viewport [Viewport] the viewport in which the SpriteStack will be displayed
        # @param index [Integer]
        def initialize(viewport, index)
          @index = index
          super(viewport, BASE_X + (active? ? ACTIVE_OFFSET : 0), BASE_Y + BUTTON_OFFSET * index)
          add_background('shop/button_list').set_z(1)
          @item_name = add_text(41, 8, 92, 18, nil.to_s, 1, color: 32)
          @item_name.draw_shadow = false
          @item_name.z = 2
          @item_price = add_text(146, 8, 37, 17, nil.to_s, 2, color: 33)
          @item_price.draw_shadow = false
          @item_price.z = 2
          # @type [UI::ItemSprite]
          @item_icon = add_sprite(3, 2, NO_INITIAL_IMAGE, type: ItemSprite)
          @item_icon.z = 3
        end

      end
    end
  end
end
