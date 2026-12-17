module UI
  # Class that allow to see the KeyBinding for the PSDK virtual key
  #
  # This object has two indexes :
  #   - main_index : It's the index of the PSDK Key we want to see
  #   - key_index : It's the index of the Binding we want to change
  #       if key_index is negative, it's not showing the index sprite
  #
  # This object has a blink state linked to #update_blink allowing to tell the key is currently being edited
  class KeyBindingViewer < SpriteStack

    private

    def create_sprites
      push(0, 0, 'key_binding/cadre')
      @main_selector = push(FT_X - 2, FKT_Y + 2, 'key_binding/selecteur_blue')
      @sub_selector = push(LT_X + 1, FKT_Y + 1, 'key_binding/selecteur_red')
      create_top_line
      create_keys
    end

    # Create the top line
    def create_top_line
      add_text(FT_X, 7, 100, 16, ext_text(8998, 0), color: 33).draw_shadow = false
      add_text(ST_X, 7, 100, 16, ext_text(8998, 1), color: 33).draw_shadow = false
      add_text(LT_X, 7, 100, 16, ext_text(8998, 2), color: 33).draw_shadow = false
    end

    # Create a single key line
    # @param index [Integer] Index of the key in the array
    # @param name [Symbol] name of the key in Input
    # @param psdk_text_id [Integer] id of the text telling the name of the key
    # @param descr_text_id [Integer] id of the text telling what the key does
    def create_key(index, name, psdk_text_id, descr_text_id)
      add_text(FT_X, FKT_Y + 16 * index, 100, 16, ext_text(8998, psdk_text_id), color: 32).draw_shadow = false
      add_text(ST_X, FKT_Y + 16 * index, 100, 16, ext_text(8998, descr_text_id), color: 32).draw_shadow = false
      4.times do |i|
        @buttons << push(LT_X + i * 16, FKT_Y + 16 * index, nil, name, i, type: KeyBinding)
      end
      @buttons << push(LT_X + 64, FKT_Y + 16 * index, nil, name, type: JKeyBinding)
    end
  end
end
