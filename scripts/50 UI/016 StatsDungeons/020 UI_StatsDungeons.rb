module UI
  # UI panel displaying end-of-dungeon statistics with a sequential reveal animation.
  #
  # Animation states:
  #   :animating  => sequential TextShowAnimation playing, :A fast-forwards, :X closes immediately
  #   :waiting    => animation done, all stats visible, only :X closes
  class StatsDungeon < SpriteStack
    # @param viewport [Viewport]
    def initialize(viewport)
      super(viewport)
      create_sprites
      create_skip_option
      @state = :animating
      @animation_created = false
    end

    # Update animation each frame.
    # Must be called by the parent scene's update_graphics.
    def update
      return if Graphics.frozen?
      return if @state == :waiting

      create_animation unless @animation_created

      @animation.update

      if @animation.done?
        @state = :waiting
      end
    end

    # Whether the scene should close.
    # @return [Boolean]
    def done?
      return Input.trigger?(:X)
    end

    # Whether the animation should be fast-forwarded (show all stats instantly).
    # Only relevant while still animating.
    # @return [Boolean]
    def fast_anim?
      return @state == :animating && Input.trigger?(:A)
    end

    # Skip the sequential animation and show all stats immediately.
    # Called by the scene when fast_anim? returns true.
    def show_all
      return if @state == :waiting

      # Restore all final text values
      @text_elements.each_with_index { |t, i| t.text = @final_texts[i] }
      @results.each_with_index      { |r, i| r.text = @final_results[i] }
      @bonus_steps_text&.opacity = 255
      @bonus_steps_icon&.opacity = 255

      # Make everything fully visible
      [@background, @skip_input, @skip_text, @fast_anim_input, @fast_anim_text].each { |s| s.opacity = 255 }

      @state = :waiting
    end

    private

    def create_sprites
      @background = add_background('stats_dungeon/background')
      @background.opacity = 0

      @text_elements = []
      @results       = []

      # Bonus steps (visible uniquement si le switch bottes premium est actif)
      if $game_switches[Yuki::Sw::Skip_Steps_Upgrade]
        @bonus_steps_text = add_text(235, 20, 80, 32, "+#{$game_variables[Yuki::Var::Skipped_Steps_After_DJ]}", 0, color: 33)
        @bonus_steps_text.draw_shadow = false
        @bonus_steps_icon = add_sprite(200, 20, 'stats_dungeon/premium_boots')
        @bonus_steps_text.opacity = 0
        @bonus_steps_icon.opacity = 0
      end

      # Store final values before creating sprites with empty text
      @final_texts = [
        ext_text(1, 20),
        ext_text(1, 21),
        ext_text(1, 22),
        ext_text(1, 23)
      ]
      @final_results = [
        $game_variables[Yuki::Var::StepDoneLastDJ].to_s,
        $game_variables[Yuki::Var::Seen_After_DJ].to_s,
        $game_variables[Yuki::Var::Caught_After_DJ].to_s,
        $game_variables[Yuki::Var::Picked_Item].to_s
      ]

      # Create all text sprites with empty content — TextShowAnimation fills them in
      4.times do |i|
        @text_elements << add_text(-30, 20 + i * 25, 180, 32, '', 2, color: 33)
        @results       << add_text(160, 20 + i * 25, 180, 32, '', 0, color: 32)
        @text_elements.last.draw_shadow = false
        @results.last.draw_shadow = false
      end
    end

    def create_skip_option
      # :X — skip / close
      @skip_text  = add_text(70, 130, 180, 32, ext_text(1, 25), 0, color: 33)
      @skip_text.draw_shadow = false
      @skip_input = add_sprite($options.language == 'fr' ? 225 : 203, 138, NO_INITIAL_IMAGE, :X, type: Android.android_ui_shortcut)
      @skip_text.opacity  = 0
      @skip_input.opacity = 0

      # :A — fast-forward animation
      @fast_anim_text  = add_text(70, 148, 180, 32, ext_text(1, 36), 0, color: 33)
      @fast_anim_text.draw_shadow = false
      @fast_anim_input = add_sprite($options.language == 'fr' ? 225 : 203, 156, NO_INITIAL_IMAGE, :A, type: Android.android_ui_shortcut)
      @fast_anim_text.opacity  = 0
      @fast_anim_input.opacity = 0
    end

    def create_animation
      @animation_created = true

      player = Yuki::Animation::Player.new

      # Fade in background and skip hint in parallel from the start
      player.play(Yuki::Animation.opacity_change(1.0, @background,  0, 255))
      player.parallel_play(Yuki::Animation.opacity_change(1.2, @skip_input,      0, 255))
      player.parallel_play(Yuki::Animation.opacity_change(1.2, @skip_text,       0, 255))
      player.parallel_play(Yuki::Animation.opacity_change(1.2, @fast_anim_input, 0, 255))
      player.parallel_play(Yuki::Animation.opacity_change(1.2, @fast_anim_text,  0, 255))

      # Sequential stat reveal — final text values come from @final_texts / @final_results
      player.play(Yuki::Animation.wait(0.1))
      player.play(Yuki::Animation::TextShowAnimation.new(0.9, @text_elements[0], '', @final_texts[0]))
      player.play(Yuki::Animation.wait(0.1))
      player.play(Yuki::Animation::TextShowAnimation.new(0.2, @results[0], '', @final_results[0]))
      if @bonus_steps_icon
        player.play(Yuki::Animation.opacity_change(0.2, @bonus_steps_icon, 0, 255))
        player.parallel_play(Yuki::Animation.opacity_change(0.2, @bonus_steps_text, 0, 255))
      end
      player.play(Yuki::Animation.wait(0.3))

      player.play(Yuki::Animation::TextShowAnimation.new(0.9, @text_elements[1], '', @final_texts[1]))
      player.play(Yuki::Animation.wait(0.1))
      player.play(Yuki::Animation::TextShowAnimation.new(0.2, @results[1], '', @final_results[1]))
      player.play(Yuki::Animation.wait(0.3))

      player.play(Yuki::Animation::TextShowAnimation.new(0.9, @text_elements[2], '', @final_texts[2]))
      player.play(Yuki::Animation.wait(0.1))
      player.play(Yuki::Animation::TextShowAnimation.new(0.2, @results[2], '', @final_results[2]))
      player.play(Yuki::Animation.wait(0.3))

      player.play(Yuki::Animation::TextShowAnimation.new(0.9, @text_elements[3], '', @final_texts[3]))
      player.play(Yuki::Animation.wait(0.1))
      player.play(Yuki::Animation::TextShowAnimation.new(0.2, @results[3], '', @final_results[3]))

      @animation = player.start
    end
  end
end