module UI
  module EVManager
    # Left panel showing the Pokemon's sprite, name, level, and nature
    class PokemonPanel < SpriteStack
      # @param viewport [Viewport]
      # @param x [Integer] base x position
      # @param y [Integer] base y position
      def initialize(viewport, x, y)
        super(viewport, x, y, default_cache: :interface)
        create_panel_graphics
      end

      # Set the displayed Pokemon and refresh all visuals
      # @param creature [PFM::Pokemon] the pokemon to display
      def pokemon=(creature)
        @pokemon = creature
        refresh
      end

      # Update GIF animation each frame
      def update
        @pokemon_sprite.update
      end

      private

      # Frame dimensions
      FRAME_WIDTH = 96
      FRAME_HEIGHT = 100

      def create_panel_graphics
        @frame = add_sprite(0, 0, 'ev_manager/pokemon_frame')
        # Use PokemonFaceSprite for proper GIF + static battler rendering
        @pokemon_sprite = PokemonFaceSprite.new(@viewport, false)
        push_sprite(@pokemon_sprite)
        @info_panel = add_sprite(0, 102, 'ev_manager/info_panel')
        @name_text = add_text(2, 104, 92, 16, '', 1, nil, color: 10)
        @level_text = add_text(2, 120, 92, 16, '', 1, nil, color: 10)
        @nature_text = add_text(2, 136, 92, 16, '', 1, nil, color: 10)
      end

      def refresh
        return unless @pokemon

        refresh_pokemon_sprite
        @name_text.text = @pokemon.given_name
        @level_text.text = format(ext_text(TEXT_FILE_ID, 8), @pokemon.level)
        @nature_text.text = @pokemon.nature_text
      end

      def refresh_pokemon_sprite
        @pokemon_sprite.data = @pokemon
        bitmap = @pokemon_sprite.bitmap
        return unless bitmap

        # Center the sprite within the frame (96x100), origin is (0,0)
        @pokemon_sprite.set_position(
          @x + (FRAME_WIDTH - bitmap.width) / 2,
          @y + (FRAME_HEIGHT - bitmap.height) / 2
        )
      end
    end
  end
end
