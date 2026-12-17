

module UI
  module MoveTeaching
    # UI part displaying the Pokémon informations in the Skill Learn scene
    class PokemonInfos < SpriteStack

      # Set the data of the Pokemon
      def data=(pokemon)
        super
        @gender.visible = false if NO_GENDER.include?(pokemon.db_symbol)
      end
      private

      def create_sprites
        @sprite = create_sprite
        @name = create_name
        @name.draw_shadow = false
        @name.align = 1
        @gender = create_gender
      end

      # @return Array of coordinates of the Pokémon face sprite
      def sprite_coordinates
        return 48, 110 # 0, 13
      end

      # @return [SymText]
      def create_name
        add_text(*name_coordinates, :given_name, type: SymText, color: 33)
      end

      # @return Array of coordinates of the Pokémon name
      def name_coordinates
        return 50, 0, 0, 13
      end

      # @return Array of coordinates of the Pokémon gender
      def gender_coordinates
        return 96, 1
      end
    end
  end
end
