module UI
  # Custom GenericBase for the Planet Log with static background
  class PlanetLogBase < GenericBase
    private
    # Return the default cache used by control buttons
    # @return [Symbol]
    def control_button_default_cache
      return :interface
    end

    # Return the class used to create control buttons
    # @return [Class]
    def control_button_class
      return PlanetLogBaseControlButton
    end

    # @return [String] the background image filename
    def background_filename
      return 'planet_ticket/background'
    end

    # Override to disable the scroll animation (static background)
    def create_background_animation
      # No animation
    end

    class PlanetLogBaseControlButton < ControlButton

      private

      # Return the name of the button texture
      # @return [String]
      def button_texture
        return 'buttons_storage'
      end
    end
  end
end
