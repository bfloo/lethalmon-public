module UI
  class FragmentMegaStone < SpriteStack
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
      add_sprite(70,98, 'gem_fragment' )
      add_text(5, 98, 180, 32, ext_text(150_005, 8), color: 9) # +1 Fragment
    end

    def create_animation
      @animation = Yuki::Animation.wait_signal { $game_temp.transition_processing == false }
      @animation.play_before(Yuki::Animation.move_discreet(0.25, self, -70, 0, 0, 0))
      @animation.play_before(Yuki::Animation.wait(1.5))
      @animation.play_before(Yuki::Animation.opacity_change(0.54, self, 255, 0))
      #@animation.play_before(Yuki::Animation.move_discreet(0.54, self, 0, 0, -70, 0))
      @animation.start
    end

  end
end
