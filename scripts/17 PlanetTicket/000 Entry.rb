module GamePlay
  class << self
    # @return [Class] the Planet Ticket scene class
    attr_accessor :planet_ticket_class

    # Open the Planet Ticket scene
    def open_planet_ticket
      return current_scene.call_scene(planet_ticket_class)
    end
  end
end
