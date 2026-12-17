module BattleUI
  # Sprite of an Ability Bar in the battle
  class AbilityBar < UI::SpriteStack
    include UI
    include GoingInOut
    include MultiplePosition
    private

    # Get the base position of the Pokemon in 1v1
    # @return [Array(Integer, Integer)]
    def base_position_v1
      return 177, 45 if enemy?

      return 2, 105
    end
    alias base_position_v2 base_position_v1

    # Get the offset position of the Pokemon in 2v2+
    # @return [Array(Integer, Integer)]
    def offset_position_v2
      return 0, 30
    end
  end
end