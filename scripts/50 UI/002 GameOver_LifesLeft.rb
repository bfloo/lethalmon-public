module UI
  class GameOver < SpriteStack
    def initialize(viewport)
      super(viewport)
      create_sprites
    end

    def create_sprites
      @background = add_sprite(0, 0, 'game_over_bg')
      with_font(20) do
      @text = add_text(230, 215, 140, 32, ext_text(1,18), color: 10)
      end
      @input = add_sprite(210, 222, NO_INITIAL_IMAGE, :B, type: Android.android_ui_shortcut)
    end
  end
end

module UI
  class LifesLeft < SpriteStack
    # Create a new MapPanel
    # @param viewport [Viewport]
    # @param zone [Studio::Zone]
    def initialize(viewport)
      super(viewport)
      create_sprites
    end

    # Update the panel animation
    def update
      return if Graphics.frozen?

      create_animation unless @animation
      @animation.update
    end

    # Tell if the animation is done and the pannel should be disposed
    def done?
      return false if Graphics.frozen?
      return true unless @animation

      return @animation.done?
    end

    private

    def create_sprites
      add_sprite(0,0, 'life_left_ui' )
      add_text(5, 98, 180, 32, ext_text(1,19) + "#{$game_variables[112]}", color: 9)
    end

    def create_animation
      @animation = Yuki::Animation.wait_signal { $game_temp.transition_processing == false }
      @animation.play_before(Yuki::Animation.move_discreet(0.54, self, -70, 0, 0, 0))
      @animation.play_before(Yuki::Animation.wait(2.5))
      @animation.play_before(Yuki::Animation.move_discreet(0.54, self, 0, 0, -70, 0))
      @animation.start
    end

  end
end
