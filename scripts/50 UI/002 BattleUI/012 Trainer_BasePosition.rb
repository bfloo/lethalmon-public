module BattleUI
  class TrainerSprite < ShaderedSprite
    # Get the base position of the Trainer in 1v1
    # @return [Array(Integer, Integer)]
    def base_position_v1
      return 242, 95 if enemy?

      return 78, 188
    end

    # Get the base position of the Trainer in 2v2+
    # @return [Array(Integer, Integer)]
    def base_position_v2
      if enemy?
        return 210, 89 if @scene.battle_info.battlers[1].size >= 2

        return 242, 95
      end

      return 58, 188
    end

    # Creates the go_in animation
    # @return [Yuki::Animation::TimedAnimation]
    def go_in_animation
      x, y = sprite_position
      origin_x = sprite_position[0] + (enemy? ? FADE_AWAY_PIXEL_COUNT : -FADE_AWAY_PIXEL_COUNT)

      return Yuki::Animation.move_discreet(0.5, self, origin_x, y, x+50, y)
    end

  end
end