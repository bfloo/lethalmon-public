module UI
  class StorageUI < GenericBaseMultiMode

    def button_background_filename
      'pc/button_background'
    end
    def background_filename
      'tcard/load_background'
    end
    def create_background_animation
    end

    # Return the default cache used by control buttons
    # @return [Symbol]
    def control_button_default_cache
      return :interface
    end

    # Return the class used to create control buttons
    # @return [Class]
    def control_button_class
      return StorageControlButton
    end

    # Generic Button used to help the player to know what key he can press
    class StorageControlButton < ControlButton

      private

      # Return the name of the button texture
      # @return [String]
      def button_texture
        return 'buttons_storage'
      end
    end
  end
end