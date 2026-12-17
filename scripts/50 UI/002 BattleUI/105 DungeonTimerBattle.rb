module Battle
  class Visual
    # Affichage du timer de donjon en combat
    module DungeonTimerVisual
      # Créé ici et non dans initialize : @viewport_sub n'y existe pas encore
      def create_graphics
        super
        return unless ::DungeonTimer.active?

        @dungeon_timer_hud = UI::DungeonTimerHUD.new(@viewport_sub)
        @to_dispose << @dungeon_timer_hud
      end

      def update
        super
        @dungeon_timer_hud&.update
      end
    end

    prepend DungeonTimerVisual
  end
end
