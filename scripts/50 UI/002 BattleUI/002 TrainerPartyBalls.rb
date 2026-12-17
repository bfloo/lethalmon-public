module BattleUI
  class TrainerPartyBalls < UI::SpriteStack

    # Get the base position of the Pokemon in 1v1
    # @return [Array(Integer, Integer)]
    def base_position_v1
      return @viewport.rect.width, 0 if enemy? && !@scene.battle_info.trainer_battle?
      return 227, 20 if enemy?

      return 0, 148
    end

    # Get the base position of the Pokemon in 2v2
    # @return [Array(Integer, Integer)]
    def base_position_v2
      return @viewport.rect.width, 0 if enemy? && !@scene.battle_info.trainer_battle?
      return 227, 20 if enemy?

      return 0, 148
    end
  end
end
