module UI
  module Dex
    # Palette et positions Lethalmon pour les boutons de la liste du Pokédex.
    class Button
      private

      # Crée les sprites du bouton.
      def create_sprites
        @but_list = add_background('But_List')
        @catch_icon = add_sprite(120, 9, 'Catch')
        @pokemon_icon = add_sprite(17, 15, NO_INITIAL_IMAGE, type: PokemonIconSprite)
        @pokemon_icon.z = @but_list.z - 1
        @id_text = list_text(38, 1, :id_text3, 33)
        @pokemon_name = list_text(38, 16, :name, 32)
        @obfuscator = add_foreground('But_ListShadow')
      end

      # Texte de bouton piloté par une propriété du Pokémon, sans ombre.
      # @param x [Integer]
      # @param y [Integer]
      # @param symbol [Symbol] méthode appelée sur le Pokémon pour la valeur affichée
      # @param color [Integer] palette de couleur du texte
      # @return [Text]
      def list_text(x, y, symbol, color)
        text = add_text(x, y, 116, 16, symbol, type: SymText, color: color)
        text.draw_shadow = false
        return text
      end
    end
  end
end
