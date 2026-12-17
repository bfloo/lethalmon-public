=begin
module UI
  class StatsDungeon < SpriteStack
    # Create a new StatsDungeon UI
    # @param viewport [Viewport]
    def initialize(viewport)
      super(viewport)
      background_image
      create_sprites
      create_skip_option
      @waiting_input = false
    end
    
    # Update the panel animation and input
    def update
      return if Graphics.frozen?
      
      create_animation unless @animation
      @animation.update
      @waiting_input = true if @animation.done? && !@waiting_input
    end
    
    # Tell if the UI should be disposed
    # Becomes true once animation is done AND player pressed X or A
    def done?
      return false unless @waiting_input
      return Input.trigger?(:X)
    end
    
    private
    
    def background_image
      @background = add_background('black_background')
    end
    
    def create_skip_option
      @skip_text = add_text(70, 160, 180, 32, ext_text(1, 25), 1, color: 9)
      @skip_input = add_sprite($options.language == 'fr' ? 225 : 203, 168, NO_INITIAL_IMAGE, :X, type: Android.android_ui_shortcut)
    end
    
    def create_sprites
      @text_elements = []
      @results = []
      @text_elements << add_text(-30, 50, 180, 32, ext_text(1, 20), 2, color: 9)
      @results << add_text(160, 50, 180, 32, "#{$game_variables[Yuki::Var::StepDoneLastDJ]}", 0, color: 9)
      @text_elements << add_text(-30, 75, 180, 32, ext_text(1, 21), 2, color: 9)
      @results << add_text(160, 75, 180, 32, "#{$game_variables[Yuki::Var::Seen_After_DJ]}", 0, color: 9)
      @text_elements << add_text(-30, 100, 180, 32, ext_text(1, 22), 2, color: 9)
      @results << add_text(160, 100, 180, 32, "#{$game_variables[Yuki::Var::Caught_After_DJ]}", 0, color: 9)
      @text_elements << add_text(-30, 125, 180, 32, ext_text(1, 23), 2, color: 9)
      @results << add_text(160, 125, 180, 32, "#{$game_variables[Yuki::Var::Picked_Item]}", 0, color: 9)
    end
    
    def create_animation
      @animation = Yuki::Animation.wait_signal { $game_temp.transition_processing == false }
      @animation.parallel_play(Yuki::Animation.opacity_change(1, @background, 0, 255))
      @animation.parallel_play(Yuki::Animation.opacity_change(1.2, @skip_input, 0, 255))
      @animation.parallel_play(Yuki::Animation.opacity_change(1.2, @skip_text, 0, 255))
      @animation.play_before(Yuki::Animation.wait(0.1))
      @animation.play_before(Yuki::Animation::TextShowAnimation.new(0.9, @text_elements[0], nil.to_s, @text_elements[0].text))
      @animation.play_before(Yuki::Animation.wait(0.1))
      @animation.play_before(Yuki::Animation::TextShowAnimation.new(0.2, @results[0], nil.to_s, @results[0].text))
      @animation.play_before(Yuki::Animation.wait(0.3))
      @animation.play_before(Yuki::Animation::TextShowAnimation.new(0.9, @text_elements[1], nil.to_s, @text_elements[1].text))
      @animation.play_before(Yuki::Animation.wait(0.1))
      @animation.play_before(Yuki::Animation::TextShowAnimation.new(0.2, @results[1], nil.to_s, @results[1].text))
      @animation.play_before(Yuki::Animation.wait(0.3))
      @animation.play_before(Yuki::Animation::TextShowAnimation.new(0.9, @text_elements[2], nil.to_s, @text_elements[2].text))
      @animation.play_before(Yuki::Animation.wait(0.1))
      @animation.play_before(Yuki::Animation::TextShowAnimation.new(0.2, @results[2], nil.to_s, @results[2].text))
      @animation.play_before(Yuki::Animation.wait(0.3))
      @animation.play_before(Yuki::Animation::TextShowAnimation.new(0.9, @text_elements[3], nil.to_s, @text_elements[3].text))
      @animation.play_before(Yuki::Animation.wait(0.1))
      @animation.play_before(Yuki::Animation::TextShowAnimation.new(0.2, @results[3], nil.to_s, @results[3].text))
      @animation.start
    end
  end
end
=end