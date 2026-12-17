module UI
  # Custom GenericBase for the IV Manager with static dark background
  class IVManagerBase < GenericBase
    private

    # Return the default cache used by control buttons
    # @return [Symbol]
    def control_button_default_cache
      return :interface
    end

    # Return the class used to create control buttons
    # @return [Class]
    def control_button_class
      return IVManagerControlButton
    end

    # @return [String] the background image filename
    def background_filename
      return 'ev_manager/background'
    end

    # Override to disable the scroll animation (static dark background)
    def create_background_animation
      # No animation
    end
    
    def button_background_filename
    end

    class IVManagerControlButton < ControlButton
      private

      # Return the name of the button texture
      # @return [String]
      def button_texture
        return 'buttons_storage'
      end
    end
  end
end