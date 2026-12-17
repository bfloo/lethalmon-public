module Battle
  class Visual
    # Animation shown when a Creature is currently selected and wait for the player to choose its actions
    class IdlePokemonAnimation
      remove_const :OFFSET_SPRITE
      OFFSET_SPRITE = [0, 0]
    end
  end
end