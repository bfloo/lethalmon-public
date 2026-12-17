module UI
  module Bag
    # List of button showing the item name
    class ButtonList < Array
      # Button showing the item name
      class ItemButton < SpriteStack

        # Create the text
        # @return [Text]
        def create_text
          text = add_text(7, 4, 0, 13, nil.to_s, color: 33)
          text.draw_shadow = false
          text.z = 2
          return text
        end
      end
    end
  end
end