module UI
  # Base UI for the Fusion scene: reuses the EV/IV Manager background & button art as placeholders
  class FusionBase < GenericBase
    private

    def create_button_background

    end

    # @return [Symbol]
    def control_button_default_cache
      return :interface
    end

    # @return [Class]
    def control_button_class
      return FusionControlButton
    end

    # @return [String] the background image filename
    def background_filename
      return 'ev_manager/background_fusion'
    end

    # Override to disable the scroll animation (static dark background)
    def create_background_animation
      # No animation
    end

    class FusionControlButton < ControlButton
      private

      # @return [String]
      def button_texture
        return 'buttons_storage'
      end
    end
  end
end
