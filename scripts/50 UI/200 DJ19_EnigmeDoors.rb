module UI
  # Classe représentant les Indices récupérés dans le Donjon 9 pour le code secret du temple
  class EnigmeDoors < SpriteStack
    # Initialise une nouvelle instance de l'interface CodeSecret
    # @param viewport [Viewport] Le viewport où afficher l'interface
    def initialize(viewport)
      super(viewport)
      create_sprites
    end

    # Crée les sprites nécessaires pour afficher les indices
    def create_sprites
      @txt_quest1 = add_text(3, 45, 30, 15, ext_text(62, 12), 0, 1, color: 9)
      @txt_quest2 = add_text(3, 85, 30, 15, ext_text(62, 13), 0, 1, color: 9)
      @txt_quest3 = add_text(3, 110, 30, 15, ext_text(62, 14), 0, 1, color: 9)
    end
  end
end
