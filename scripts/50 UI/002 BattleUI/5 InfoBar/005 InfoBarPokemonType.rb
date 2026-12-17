module BattleUI
  class InfoBar < UI::SpriteStack
    def create_type_sprite
      add_sprite(*type1_coordinates, NO_INITIAL_IMAGE, false, type: BattleType1Sprite)
      add_sprite(*type2_coordinates, NO_INITIAL_IMAGE, false, type: BattleType2Sprite)
    end

    def type1_coordinates
      return 32, 18 if enemy_boss?
      return 32, 19 if enemy?

      return 47, 19
    end

    def type2_coordinates
      return 50, 18 if enemy_boss?
      return 50, 19 if enemy?

      return 65, 19
    end
  end
end

module SpritePatch
  def create_sprites
    super
    create_type_sprite
    create_not_catchable
  end
end

module BattleUI
  class InfoBar < UI::SpriteStack
    prepend SpritePatch
  end
end