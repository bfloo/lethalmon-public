module UI
  # Classe représentant les Indices récupérés dans le Donjon 9 pour le code secret du temple
  class CodeSecret < SpriteStack
    # Initialise une nouvelle instance de l'interface CodeSecret
    # @param viewport [Viewport] Le viewport où afficher l'interface
    def initialize(viewport)
      super(viewport)
      create_sprites
    end

    # Crée les sprites nécessaires pour afficher les indices
    def create_sprites

      # Les switch 961, 962 et 963 correspondent aux switches ingame qui sont activé quand un indice est récupéré

      # Texte de la somme des chiffres
      if $game_switches[961] == true
        somme = $game_variables[961].digits.sum
        text_final_a = ext_text(1, 12) + somme.to_s

        @text_objectC = add_text(7, 35, 30, 20, text_final_a, 0, 1, color: 9)
      end
      # Texte d'un des chiffres exactes
      if $game_switches[962] == true
        somme = $game_variables[961].digits.reverse
        index = $game_variables[958]
        chiffre_exact = somme[index]
        position_text = ext_text(1, 7 + index) # 2, 3, 4 pour les trois chiffres
        text_b = position_text + chiffre_exact.to_s

        @text_objectb = add_text(7, 50, 30, 20, text_b, 0, 1, color: 9)
      end
      # Texte de la parité des chiffres
      if $game_switches[963] == true
        # Récupère les chiffres et initialise un tableau pour stocker le texte formaté
        chiffres = $game_variables[961].digits.reverse
        texts = []

        # Parcourt chaque chiffre et génère le texte correspondant
        chiffres.each do |chiffre|
          parity_text = chiffre.even? ? ext_text(1, 10) : ext_text(1, 11)
          texts << parity_text # Stocke le texte généré
        end

        # Génère la chaîne de texte finale avec les valeurs calculées
        text_final_c = texts.join(" / ")

        # Ajoute l'affichage de l'UI
        @text_objectC = add_text(7, 65, 30, 20, text_final_c, 0, 1, color: 9)
      end
    end
  end
end
