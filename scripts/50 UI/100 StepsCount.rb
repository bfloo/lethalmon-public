module UI
  # Classe représentant l'interface des pas dans un donjon
  class StepsCount < SpriteStack
    # Initialise une nouvelle instance de l'interface StepsCount
    # @param viewport [Viewport] Le viewport où afficher l'interface
    # @param dungeon_steps [Integer] Le nombre initial de pas effectués dans le donjon
    def initialize(viewport, dungeon_steps)
      super(viewport)
      @step_done = dungeon_steps.to_s
      @step_max = $game_variables[996].to_s # Nombre maximum de pas
      @text_object = nil # Texte affiché dans l'UI
      create_sprites
    end

    # Crée les sprites nécessaires pour afficher le texte des pas
    def create_sprites
      create_background
      create_text
    end

    def create_text
      text_complet = "#{@step_done}/#{@step_max}" # Formatage du texte à afficher
      @text_object = add_text(20, 10, 35, 20, text_complet, 0, 1, color: 9) # Affichage centré avec une couleur spécifique
      create_explo_left unless $game_switches[Yuki::Sw::DISCOVERY_MODE]
    end

    def create_explo_left
      number_explo = $game_variables[997]
      if number_explo == -1
        number_explo = 0
      end
      # "Explo %<count>d/3" (Data/Text/Dialogs/150005.csv)
      @explo_left = add_text(4, 30, 35, 20, format(ext_text(150_005, 10), count: number_explo), color: 9)
    end

    def create_background
      add_background('steps_count_bg')
    end

    # Met à jour le texte de l'interface si les valeurs changent
    def update
      # Récupération des nouvelles valeurs dynamiques
      new_step_done = PFM.game_state.dungeon_steps.to_s
      new_step_max = $game_variables[996].to_s

      # Vérification des changements et mise à jour du texte
      if @step_done != new_step_done || @step_max != new_step_max
        @step_done = new_step_done
        @step_max = new_step_max
        @text_object.text = "#{@step_done}/#{@step_max}" # Mise à jour du texte affiché
      end
    end
  end
end
