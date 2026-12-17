module UI
  # UI part displaying the generic information of the Pokemon in the Summary
  class Summary_Top < SpriteStack
    # Create a new Memo UI for the summary
    # @param viewport [Viewport]
    def initialize(viewport)
      super(viewport, 0, 0, default_cache: :interface)
      init_sprite
    end

    # Set the Pokemon shown
    # @param pokemon [PFM::Pokemon]
    def data=(pokemon)
      super
      @gender.visible = false if NO_GENDER.include?(pokemon.db_symbol) || pokemon.egg?
      @item.visible = false if pokemon.egg?
      @ball.set_bitmap(data_item(pokemon.captured_with).icon, :icon)
      @star.visible = pokemon.shiny && !pokemon.egg?
      @pokerus.visible = pokemon.pokerus_affected? && !pokemon.egg?
      return unless @pokerus.visible

      @pokerus.load(pokemon.pokerus_cured? ? pokerus_cured_icon : pokerus_affected_icon, :interface)
    end
    private

    def init_sprite
      @sprite = create_sprite
      @name = create_name_text
      @gender = create_gender
      @item = create_item
      @ball = create_ball
      @star = create_star
      @pokerus = create_pokerus
      create_status
    end

    # @return [SymText]
    def create_name_text
      text = add_text(7, 9, 100, 16, :given_name, 1, type: SymText, color: 33)
      text.draw_shadow = false
      text
    end

    # @return [Sprite]
    def create_pokerus
      push(12, 41, 'icon_pokerus_affected')
    end

    # @return [Sprite]
    def create_star
      push(14, 28, 'shiny')
    end

    # @return [GenderSprite]
    def create_gender
      push(104, 12, nil, type: GenderSprite)
    end

    # @return [Sprite]
    def create_ball
      push(94, 38, nil, ox: 16, oy: 16)
    end

    # @return [RealHoldSprite]
    def create_item
      push(72 + 5, 93, nil, type: RealHoldSprite)
    end

    # Unused for now
    # @return [Sprite]
    def create_fake_bg_ball
      puts "created fake bg ball"
      push(0, 0, 'summary/fake_bg_ball')
    end
  end
end