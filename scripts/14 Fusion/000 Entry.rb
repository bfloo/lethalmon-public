module GamePlay
  class << self
    # @return [Class] the Fusion scene class
    attr_accessor :fusion_scene_class

    # Open the Fusion scene
    def open_fusion_scene
      return current_scene.call_scene(fusion_scene_class)
    end
  end
end
