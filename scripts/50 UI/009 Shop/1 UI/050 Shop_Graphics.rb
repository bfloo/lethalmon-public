module UI
  module Shop
    # UI element showing the item description
    class ItemDesc < SpriteStack
      # Zoom factor applied to the party Pokemon icons shown for TM/HM items
      PARTY_ICON_ZOOM = 1
      # Number of icon columns in the party icon grid
      PARTY_ICON_COLS = 2
      # X coordinate of the first party icon column center
      PARTY_ICON_START_X = 18
      # Horizontal distance between two party icon column centers
      PARTY_ICON_COL_PITCH = 28
      # Y coordinate of the first party icon row center (empty area between the description text and the bottom row)
      PARTY_ICON_START_Y = -88
      # Vertical distance between the two party icon row centers
      PARTY_ICON_ROW_PITCH = 28

      # Update the move info shown when the item is a TM/HM
      # @param skill [PFM::Skill, nil] nil hides the move info
      def move=(skill)
        @move_category.data = skill
        @move_power.visible = @move_accuracy.visible = !skill.nil?
        update_party_icons(skill)
        return unless skill

        texts = text_file_get(27)
        @move_power.text = "#{texts[37]} : #{skill.power_text}"
        @move_accuracy.text = "#{texts[39]} : #{skill.accuracy_text}"
      end

      private

      def create_sprites
        @item_desc_window = add_background('shop/item_desc_window')
        @item_desc_name = add_text(22, 8, 150, 9, nil.to_s, color: 33)
        @item_desc_name.draw_shadow = false
        @item_desc_text = add_text(10, 22, 286, 16, nil.to_s, color: 32)
        @item_desc_text.draw_shadow = false
        @item_in_stock = add_text(23, 73, 145, 13, nil.to_s, color: 33)
        @item_in_stock.draw_shadow = false
        @img_item_in_bag = add_sprite(256, 76, 'shop/img_item_in_bag')
        @nb_item_bag = add_text(276, 76, 23, 8, nil.to_s, color: 33)
        @nb_item_bag.draw_shadow = false
        @move_category = push(86, 6, nil, type: CategorySprite)
        @move_power = add_text(124, 8, 80, 9, nil.to_s, color: 33)
        @move_power.draw_shadow = false
        @move_accuracy = add_text(206, 8, 90, 9, nil.to_s, 2, color: 33)
        @move_accuracy.draw_shadow = false
        create_party_icons
      end

      # Create the party Pokemon icons used to show if each team member can learn the shown move
      def create_party_icons
        @gray_shader = Shader.create(:tone_shader)
        @gray_shader.set_float_uniform('tone', Tone.new(0, 0, 0, 255))
        @party_icons = Array.new(6) do |i|
          col = i % PARTY_ICON_COLS
          row = i / PARTY_ICON_COLS
          x = PARTY_ICON_START_X + col * PARTY_ICON_COL_PITCH
          y = PARTY_ICON_START_Y + row * PARTY_ICON_ROW_PITCH
          icon = push(x, y, nil, type: PokemonIconSprite)
          icon.zoom_x = icon.zoom_y = PARTY_ICON_ZOOM
          icon
        end
        @party_icon_crosses = Array.new(6) do |i|
          col = i % PARTY_ICON_COLS
          row = i / PARTY_ICON_COLS
          x = PARTY_ICON_START_X + col * PARTY_ICON_COL_PITCH
          y = PARTY_ICON_START_Y + row * PARTY_ICON_ROW_PITCH
          cross = add_sprite(x, y + 4, 'shop/cross_x', ox: 5, oy: 5)
          cross.visible = false
          cross
        end
      end

      # Update the party Pokemon icons according to their ability to learn the shown move
      # @param skill [PFM::Skill, nil] nil hides every icon
      def update_party_icons(skill)
        @party_icons.each_with_index do |icon, index|
          pokemon = skill && $actors[index]
          cross = @party_icon_crosses[index]
          next (icon.visible = cross.visible = false) unless pokemon

          icon.visible = true
          icon.data = pokemon
          # can_learn? returns false only when the Pokemon truly cannot learn the move (or is an egg) ;
          # it returns nil when the move is already known, which should NOT be shown as grayed out.
          cannot_learn = pokemon.can_learn?(skill.db_symbol) == false
          icon.shader = cannot_learn ? @gray_shader : nil
          cross.visible = cannot_learn
        end
      end
    end
  end
end
