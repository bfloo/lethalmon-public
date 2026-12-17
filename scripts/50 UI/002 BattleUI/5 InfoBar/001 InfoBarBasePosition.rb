module BattleUI
  # Object that show the Battle Bar of a Pokemon in Battle
  # @note Since .25 InfoBar completely ignore bank & position info about Pokemon to make thing easier regarding positionning
  class InfoBar < UI::SpriteStack
    # Get the base position of the Pokemon in 1v1
    # @return [Array(Integer, Integer)]
    def base_position_v1
      return 0, 13 if enemy_boss?
      return 0, 9 if enemy?

      return 184, 140
    end
    module InfoBarBossPatch
      # Get the base position of the Pokemon in 2v2+
      # @return [Array(Integer, Integer)]
      def base_position_v2
        return 0, 6 if enemy_boss?
        return 0, 9 if enemy?

        return 184, 122
      end

      # Get the offset position of the Pokemon in 2v2+
      # @return [Array(Integer, Integer)]
      def offset_position_v2
        return 0, 40 if enemy_boss?
        return 0, 36 if enemy?

        return 0, 32
      end
    end
  end
end