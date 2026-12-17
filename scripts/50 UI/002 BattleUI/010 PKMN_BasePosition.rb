module BattleUI
  class PokemonSprite < ShaderedSprite

    # Pokemon sprite zoom
    # @return [Integer]
    #def sprite_zoom
    #  return 1 if enemy?

    #  return 1.34
    #end

    # Get the base position of the Pokemon in 1v1
    # @return [Array(Integer, Integer)]
    def base_position_v1
      return 255, 100 if enemy?

      return 112, 188
    end

    # Get the base position of the Pokemon in 2v2+
    # @return [Array(Integer, Integer)]
    def base_position_v2
      return 220, 95 if enemy?

      return 82, 188
    end

    # Get the offset position of the Pokemon in 2v2+
    # @return [Array(Integer, Integer)]
    def offset_position_v2
      return 63, 2 if enemy?

      return 55, 2
    end

  end
end