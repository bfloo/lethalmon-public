module UI
  # Sprite that show the status of a Pokemon
  class PartyStatusSprite < SpriteSheet
    # Name of the image in Graphics/Interface
    IMAGE_NAME = 'team/statuts'
    # Name of the image in Graphics/Interface
    IMAGE_NAME_DEFAULT = 'team/statutsen'
    # Number of official states
    STATE_COUNT = 10
    # Create a new Status Sprite
    # @param viewport [Viewport, nil] the viewport in which the sprite is stored
    def initialize(viewport)
      super(viewport, 1, STATE_COUNT)
      filename = IMAGE_NAME + $options.language
      filename = IMAGE_NAME_DEFAULT unless RPG::Cache.interface_exist?(filename)
      set_bitmap(filename, :interface)
    end

    # Set the Pokemon used to show the status
    # @param pokemon [PFM::Pokemon, nil]
    def data=(pokemon)
      self.sy = pokemon.status if (self.visible = (pokemon ? true : false))
    end
  end
end