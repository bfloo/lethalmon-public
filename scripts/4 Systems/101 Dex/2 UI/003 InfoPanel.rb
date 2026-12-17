module UI
  module Dex
    # Panneau d'informations du Pokédex, réagencé aux couleurs et positions Lethalmon.
    class InfoPanel
      private

      # Crée les sprites du panneau.
      def create_sprites
        add_background('WinInfos')
        @detail_sprites = [
          add_sprite(8, 4, 'Catch'),
          plain_text(148, 5, 'N.'),
          symbol_text(160, 5, :dex_id, 33),
          symbol_text(28, 5, @form_name_symbol, 33),
          symbol_text(9, 27, :pokedex_species, 33),
          symbol_text(9, 87, :pokedex_egg_groups, 33),
          symbol_text(9, 67, :pokedex_weight, 33),
          symbol_text(112, 67, :pokedex_height, 33),
          add_sprite(25, 47, NO_INITIAL_IMAGE, true, type: Type1Sprite),
          add_sprite(112, 47, NO_INITIAL_IMAGE, true, type: Type2Sprite)
        ]
      end

      # Texte piloté par une propriété du Pokémon affiché, sans ombre.
      # @param x [Integer]
      # @param y [Integer]
      # @param symbol [Symbol] méthode appelée sur le Pokémon pour la valeur affichée
      # @param color [Integer] palette de couleur du texte
      # @return [Text]
      def symbol_text(x, y, symbol, color)
        text = add_text(x, y, 116, 16, symbol, type: SymText, color: color)
        text.draw_shadow = false
        return text
      end

      # Texte fixe, indépendant du Pokémon affiché, sans ombre.
      # @param x [Integer]
      # @param y [Integer]
      # @param content [String]
      # @return [Text]
      def plain_text(x, y, content)
        text = add_text(x, y, 116, 16, content, color: 33)
        text.draw_shadow = false
        return text
      end
    end
  end
end
