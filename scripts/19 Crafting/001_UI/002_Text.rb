# ============================================================
# UI::CraftSystemUI::Texts
# ------------------------------------------------------------
# Module handling text elements of the Craft System UI.
# Responsible for creating and updating displayed texts
# such as the ingredient header and current category name.
# ============================================================

module UI
  module CraftSystemUI
    module Texts

      # Create the text elements of the crafting interface.
      # Initializes the ingredient header and current category label.
      # @return [void]
      def create_texts
        @text_frame = add_text(239, 5, 0, 16, ext_text(140000, 14), 1, 1, color: 33)
        @text_frame.draw_shadow = false
        @text_ingredient = add_text(159, 37, 154, 24, ext_text(150_005, 4), 1, color: 33) # INGREDIENTS
        @text_ingredient.draw_shadow = false
        @text_category   = add_text(7, 37, 134, 24, category_name, 1, color: 33)
        @text_category.draw_shadow = false
        @text_selected_item = add_text(168, 178, 134, 24, '', 1, color: 32)
        @text_selected_item.draw_shadow = false
      end

      # Update the displayed category name.
      # Called when the current category changes.
      # @return [void]
      def update_category_text
        @text_category.text = category_name
      end

      def update_selected_item_text(recipe)
        data = recipe_data(recipe)
        @text_selected_item.text = data ? data_item(data[:result]).exact_name : ''
      end
    end
  end
end
