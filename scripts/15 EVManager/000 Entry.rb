module GamePlay
  class << self
    # @return [Class] the EV manager scene class
    attr_accessor :ev_manager_class

    # Open the EV manager scene
    def open_ev_manager
      return current_scene.call_scene(ev_manager_class)
    end
  end
end
