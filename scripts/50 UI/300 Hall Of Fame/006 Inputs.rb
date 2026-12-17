module GamePlay
  # Hall Of Fame scene
  class Hall_of_Fame
    # Update the inputs only at the end of the animation
    def update_inputs
      return unless @animation_state == 3

      if Input.trigger?(:B) || Input.trigger?(:A)
        Audio.bgm_fade(3000)
        fade_animation = Yuki::Animation.opacity_change(3.0, @fade_sprite, 0, 255)
        launch_animation(fade_animation)
        @running = false
      end
    end
  end
end
