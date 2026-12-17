module BattleUI
  # Object that show the Battle Bar of a Pokemon in Battle
  # @note Since .25 InfoBar completely ignore bank & position info about Pokemon to make thing easier regarding positionning
  class InfoBar < UI::SpriteStack
    def create_status
      return add_sprite(85, 21, NO_INITIAL_IMAGE, type: StatusSprite) if enemy?
      add_sprite(24, 21, NO_INITIAL_IMAGE, type: StatusSprite)
    end

    def create_gender_sprite
      return add_sprite(76, 0, NO_INITIAL_IMAGE, type: GenderSprite) if enemy_boss?
      return add_sprite(76, 1, NO_INITIAL_IMAGE, type: GenderSprite) if enemy?
      add_sprite(94, 1, NO_INITIAL_IMAGE, type: GenderSprite)
    end

    def create_star
      return push(109, 2, 'shiny') if enemy?

      return push(17, 2, 'shiny')
    end

    def is_catchable?
      return false if $game_switches[127]
      return false if $game_switches[128]

      return true
    end

    def create_not_catchable
      return add_sprite(125, 7, 'battle/no_catch') if enemy? && !is_catchable?
    end
    def create_catch_sprite
      return add_sprite(4, 1, 'battle/ball', type: PokemonCaughtSprite) if enemy?
    end
  end
end