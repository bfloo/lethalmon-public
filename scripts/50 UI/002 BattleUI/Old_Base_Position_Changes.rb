=begin
module BattleUI
  class PokemonSprite3D < PokemonSprite
    # Get the base position of the Pokemon in 1v1
    # @return [Array<Integer, Integer>]
    def base_position_v1
      return 82, 18 if enemy?

      return -34, 84 # +20 en Y par rapport au code de base
    end
  end
end

module UI
  class BallBurst < SpriteSheet
    # Get the base position of the burst in 1v1
    # @param bank
    # @return [Array<Integer, Integer>]
    def base_position_v1(bank)
      return 250, 73 if bank == 1

      return 137, 110 # +20 en Y par rapport au code de base
    end
  end
  class ThrowingBallSprite3D < SpriteSheet
    # Get the base position of the ball in 1v1
    # @param bank [Integer]
    # @return [Array<Integer, Integer>]
    def base_position_v1(bank)
      return 242, 73 if bank == 1

      return 1, 175 # +20 en Y par rapport au code de base
    end
  end
  class StatAnimation < SpriteSheet
    # Get the base position of the status in 1v1
    # @return [Array<Integer, Integer>]
    def stat_position_1v1
      return enemy? ? [235, 141] : [105, 226] if battle_3d? # 226 au lieu de 206 en Y

      return enemy? ? [241, 142] : [81, 185]
    end
  end
end

=end