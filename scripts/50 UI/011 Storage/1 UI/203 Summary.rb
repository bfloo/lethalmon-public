module UI
  module Storage
    class Summary < UI::SpriteStack

      private 

      def create_pokemon
        no_egg @id_text = add_text(2, 17, 0, 16, :id_text, color: 10, type: SymText)
        @id_text.z = 6
        add_text(15, 25, 79, 15, :name, 1, color: 10, type: SymText).z = 6
        @sprite = add_sprite(55, 142, NO_INITIAL_IMAGE, type: UI::PokemonFaceSprite).set_z(6)
        add_text(15, 143, 79, 15, :given_name, 1, color: 10, type: SymText).z = 6
        no_egg add_sprite(96, 146, NO_INITIAL_IMAGE, type: UI::GenderSprite).set_z(6)
        no_egg add_sprite(62, 161, 'pc/lv_')
        @level_text = add_text(64, 156, 0, 15, ext_text(1, 37), color: 10)
        no_egg @pokemon_level = add_text(83, 156, 0, 15, :level_text, 0, color: 10, type: SymText)
        @level_text.z = 6
        @pokemon_level.z = 6
        no_egg add_sprite(5, 172, NO_INITIAL_IMAGE, type: UI::Type1Sprite).set_z(6)
        no_egg add_sprite(57, 172, NO_INITIAL_IMAGE, type: UI::Type2Sprite).set_z(6)
        no_egg @shiny_icon = add_sprite(11, 52, 'shiny')
        @shiny_icon.set_z(6)
        no_egg @pokerus_icon = add_sprite(87, 51, 'icon_pokerus_affected')
        @pokerus_icon.set_z(6)
        # Todo Add Symbols
        @transitionning_texts = [
          add_text(8, 189, 0, 15, :nature_text, color: 10, type: SymText),
          add_text(8, 189, 0, 15, :ability_name, color: 10, type: SymText),
          add_text(8, 189, 0, 15, :item_name, color: 10, type: SymText)
        ]
        @transitionning_texts.each { |text| no_egg(text) }
      end
    end
  end
end