module UI
  # UI component that shows a shortcut item
  class ShortcutElement < SpriteStack

    private

    def create_background
      add_background('shop/shortcut_button_list')
    end

    def create_item_name
      add_text(37, 8, 92, 18, data_item(@data).exact_name, 1, color: 33).draw_shadow = false
    end

    def create_quantity
      return if @data == 0 || @data == :__undef__

      add_text(127, 8, 38, 16, "ｘ#{$bag.item_quantity(@data)}".to_pokemon_number, 2, 0, color: 33).draw_shadow = false
    end
  end
end
