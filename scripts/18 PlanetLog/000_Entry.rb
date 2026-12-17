module GamePlay
  class << self
    # @return [Class] the Planet Log scene class
    attr_accessor :planet_log_class

    # Open the Planet Log scene
    def open_planet_log
      return current_scene.call_scene(planet_log_class)
    end
  end
end
