module BattleUI
  # Object that show the Battle Bar of a Pokemon in Battle
  # @note Since .25 InfoBar completely ignore bank & position info about Pokemon to make thing easier regarding positionning
  class InfoBar < UI::SpriteStack

    def create_name
      if enemy?
        return with_font(20) do
          @name = add_text(17, 0, 0, 16, :given_name, 0, 1, color: 10, type: SymText)
        end
      end

      with_font(20) do
        @name = add_text(28, 0, 0, 16, :given_name, 0, 1, color: 10, type: SymText)
      end
    end

    def create_level
      return add_text(88, -2, 0, 16, :level_battle_text, 0, 1, color: 10, type: self.class::SymText) if enemy?

      add_text(105, -2, 0, 16, :level_battle_text, 0, 1, color: 10, type: SymText)
    end

  end
end