module UI
  # Custom GenericBase for the Planet Ticket with static background
  class PlanetTicketBase < GenericBase
    private

    # @return [String] the background image filename
    def background_filename
      return 'planet_ticket/background'
    end

    # Override to disable the scroll animation (static background)
    def create_background_animation
      # No animation
    end
  end
end
