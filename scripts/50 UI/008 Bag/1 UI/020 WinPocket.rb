module UI
  module Bag
    # UI element showing the name of the Pocket in the bag
    class WinPocket < SpriteStack
      # Create the text
      # @return [Text]
      def create_text
        text = add_text(5, 9, 87, 13, nil.to_s, 1, 1, color: 32)
        text.z = 2
        return text
      end
    end
  end
end