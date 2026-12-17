module BattleUI
  # Here we only deal with the method for creating graphic elements associated with a Battleback when BATTLE_CAMERA_3D is activated. This is an example, so feel free to create your own.
  # Reminder : All the coordinates are calculated from the center of your Viewport which is :
  # x = Graphics.width and y = Graphics.height
  class LethalmonForest < Battleback3D
    # Function that define the Battleback
    # To create your own Battleback you need to follow the same pattern
    # @param viewport [Viewport]
    # @param scene [Battle::Scene]
    def initialize(viewport, scene)
      super
    end

    # Create all the graphic elements for the BattleBack
    def create_graphics
      # Ground Sprites
      @background = add_battleback_element(@path, "back_forest")
    end

    # Return the path for the resources
    def resource_path
      "animated_camera/Lethalmon Forest/"
    end
  end
end
