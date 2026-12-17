module UI
  class TitleControls < SpriteStack
    # Get the pokedex bg button
    # @return [Sprite]
    attr_reader :pokedex_bg
    attr_reader :quit_bg
    # Global Pokedex activated ?
    # @return [Boolean]
    attr_reader :pokedex_activated
    
    BASE_X = 160
    
    def initialize(viewport)
      super(viewport, 0, 240, default_cache: :title)
      @pokedex_activated = PokedexGlobal.pokedex_data_available?
      create_sprites
      self.index = 0
      @wait_duration = Configs.scene_title_config.control_wait || 0.5
      create_animation
    end
    
    # Set the index of the selection
    # @param index [Integer]
    def index=(index)
      @index = index
      
      @play_bg.visible = index == 0
      
      if @pokedex_activated
        @pokedex_bg.visible = index == 1
        @credit_bg.visible = index == 2
        @quit_bg.visible = index == 3
      else
        @credit_bg.visible = index == 1
        @quit_bg.visible = index == 2
      end
    end
    
    private
    
    def create_sprites
      create_button_shader
      create_play_bg
      create_play_text
      create_pokedex_bg
      create_pokedex_text
      create_credits_bg
      create_credit_text
      create_quit_bg
      create_quit_text
    end
    
    def create_play_bg
      @play_bg = add_sprite(BASE_X, 150, 'shader_bg')
      @play_bg.ox = @play_bg.width / 2
      @play_bg.shader = @shader
    end
    
    def create_play_text
      @font_id = 20
      add_text(BASE_X, 148, 0, 24, text_get(32, 77).capitalize, 1, 1, color: 9)
    end
    
    def create_pokedex_bg
      return unless @pokedex_activated
      
      @pokedex_bg = add_sprite(BASE_X, 170, 'shader_bg')
      @pokedex_bg.ox = @pokedex_bg.width / 2
      @pokedex_bg.shader = @shader
    end
    
    def create_pokedex_text
      return unless @pokedex_activated
      
      @font_id = 20
      add_text(BASE_X, 168, 0, 24, ext_text(150_005, 6), 1, 1, color: 9) # Pokedex
    end
    
    def create_quit_text
      @font_id = 20
      add_text(BASE_X, 208, 0, 24, text_get(26, 24), 1, 1, color: 9)
    end
    
    def create_quit_bg
      @quit_bg = add_sprite(BASE_X, 210, 'shader_bg')
      @quit_bg.ox = @quit_bg.width / 2
      @quit_bg.shader = @shader
    end
    
    def create_credits_bg
      @credit_bg = add_sprite(BASE_X, @pokedex_activated ? 190 : 170, 'shader_bg')
      @credit_bg.ox = @credit_bg.width / 2
      @credit_bg.shader = @shader
    end
    
    def create_credit_text
      @font_id = 20
      add_text(BASE_X, @pokedex_activated ? 188 : 168, 0, 24, ext_text(150_005, 7), 1, 1, color: 9) # Credits
    end
  end
end
