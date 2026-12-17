module UI
  class SaveBase < GenericBase
    def background_filename
      'load/new/load_background'
    end
    # Return the name of the button background
    # @return [String]
    def button_background_filename
      'load/new/button_background'
    end
    def create_background_animation
    end

    def create_control_button
      # @type [Array<ControlButton>]
      @ctrl = Array.new(4) { |index| ControlButtonNew.new(@viewport, index, @keys[index]) }
    end

    class ControlButtonNew < SpriteStack
      # Array of button coordinates
      COORDINATES = [[3, 219], [83, 219], [163, 219], [243, 219]]
      # Create a new Button
      # @param viewport [Viewport]
      # @param coords_index [Integer] index of the coordinates to use in order to position the button
      # @param key [Symbol] key to show by default
      def initialize(viewport, coords_index, key)
        super(viewport, *COORDINATES[coords_index], default_cache: :interface)
        @background = add_background('load/new/buttons')
        # @type [KeyShortcut]
        @key_button = add_sprite(2, 1, NO_INITIAL_IMAGE, key, type: Android.android_ui_shortcut) # TODO : Changer ceci pour Android
        with_font(text_font) { @text = add_text(17, 4, 51, 13, nil.to_s, 1, 0, color: text_color(coords_index)) }
        @coords_index = coords_index
        self.pressed = false
        self.z = 501
      end

      # Set the button pressed
      # @param pressed [Boolean] if the button is pressed or not
      def pressed=(pressed)
        @background.set_rect_div(@coords_index == 3 ? 1 : 0, pressed ? 1 : 0, 2, 2)
        @background.src_rect.x += 1 if @coords_index == 3
        @background.src_rect.y += 1 if pressed
      end
      alias set_press pressed=

      # Set the text shown by the button
      # @param value [String] text to show
      def text=(value)
        return unless value.is_a?(String) || value.nil?

        @text.text = value if value
        self.visible = (value ? true : false)
      end

      # Set the key shown by the button
      # @param value [Symbol]
      def key=(value)
        return unless value.is_a?(Symbol)

        @key_button.find_key(value)
      end

      private

      # Retrieve the color of the text
      # @param coords_index [Integer] index of the coordinates to use in order to position the button
      # @return [Integer]
      def text_color(coords_index)
        coords_index == 3 ? 21 : 20
      end

      # Retrieve the id of the font used to show the text
      # @return [Integer]
      def text_font
        20
      end
    end
  end
end
