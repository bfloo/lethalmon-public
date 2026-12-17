module UI
  module Quest
    # UI element displaying a quest category
    class CategoryDisplay < SpriteStack
      remove_const :TEXT_CATEGORY
      # All the category text getters
      TEXT_CATEGORY = {
        primary: [:ext_text, 9006, 5],
        finished: [:ext_text, 9006, 7],
      }
      private

      def create_category_text
        @text = add_text(*text_coordinates, 88, 0, send(*TEXT_CATEGORY[@category]), 1, color: 33)
        @text.draw_shadow = false
      end

      # Update the states of the arrows according to current category
      def update_arrows
        case @category
        when :primary
          @right_arrow.visible = true
          @left_arrow.visible = false
        when :finished
          @left_arrow.visible = true
          @right_arrow.visible = false
        end
      end
    end
  end
end
