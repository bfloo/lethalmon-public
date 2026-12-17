module GamePlay
  class << self
    # @return [Class] the IV manager scene class
    attr_accessor :iv_manager_class

    # Open the IV manager scene
    def open_iv_manager
      return current_scene.call_scene(iv_manager_class)
    end
  end
end