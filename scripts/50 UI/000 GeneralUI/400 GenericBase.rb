module UI
  # Generica base UI for most of the scenes
  class GenericBase < SpriteStack

      # Return the win_text and create it if needed
      # @return [Text]
      def win_text
        @win_text_background ||= add_sprite(0, 217, 'team/Win_Txt').set_z(502)
        @win_text ||= add_text(5, 222, 238, 15, nil.to_s, color: 9)
        @win_text.draw_shadow = false
        @win_text.z = 502
        @win_text
      end

    # Generic Button used to help the player to know what key he can press
    class ControlButton < SpriteStack

      # Create a new Button
      # @param viewport [Viewport]
      # @param coords_index [Integer] index of the coordinates to use in order to position the button
      # @param key [Symbol] key to show by default
      # @param default_cache [Symbol] the cache to use for loading button assets
      def initialize(viewport, coords_index, key, default_cache: :pokedex)
        super(viewport, *COORDINATES[coords_index], default_cache: default_cache)
        @background = add_background(button_texture)
        # @type [KeyShortcut]
        @key_button = add_sprite(*key_button_position, NO_INITIAL_IMAGE, key, type: Android.android_ui_shortcut)
        with_font(text_font) { @text = add_text(*text_rect, nil.to_s, color: text_color(coords_index)) }
        @text.draw_shadow = false
        @coords_index = coords_index
        self.pressed = false
        self.z = 501
      end

      # Return the text rectangle (x, y, width, height)
      # @return [Array(Integer, Integer, Integer, Integer)]
      def text_rect
        return [17, 4, 51, 13]
      end

      # Return the position of the key button icon
      # @return [Array(Integer, Integer)]
      def key_button_position
        return [1, 1]
      end
    end
  end
end