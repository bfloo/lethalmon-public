module UI
  module Dex
    # Overlay plein écran affiché à la place des informations quand la créature
    # a été vue mais jamais capturée. Sans équivalent dans le moteur.
    class NoInfoPanel < SpriteStack
      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport, default_cache: :pokedex)
        create_sprites
      end

      private

      # Crée les sprites de l'overlay.
      # NoInfo.png fait 320x240, soit la taille de l'écran : le positionnement est
      # donc à (0, 0) et non calé sur le panneau d'infos.
      def create_sprites
        add_background('NoInfo')
        add_text(20, 110, 298, 16, ext_text(9000, 170), 1, 1, color: 32)
      end
    end
  end
end
