module UI
  module Quest
    # UI element showing the object list
    class ObjectiveList < SpriteStack

      # Update the text depending on the forwarded data
      # @param data [Array<Array<String, Boolean>>]
      def update_text(data)
        @text.y = y + 1
        @index_text = 0
        text = ''
        # Reducing by 4 to get an index and to account for the first 4 items
        # Useful to make sure the player can't scroll until he sees only one objective
        @max_index = (data.size - 4).clamp(0, Float::INFINITY)
        data.each_with_index do |arr, i|
          # color = arr[1] ? '\c[13]' : '\c[12]'
          text += arr[0]
          text += "\n" if i < data.size - 1
        end
        @text.multiline_text = text
        update_arrows
      end

      private

      def create_text
        @text = add_text(5, 0, 272, 16, '', color: 32)
        @text.draw_shadow = false
      end
    end
  end
end
