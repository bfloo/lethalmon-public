module BattleUI
  # Sprite of a Pokemon in the battle
  class PokemonSprite < ShaderedSprite
    # Set the origin of the sprite & the shadow
    # @param ox [Numeric]
    # @param oy [Numeric]
    # @return [self]
    def set_origin(ox, oy)
      super
    end

    # Set the zoom of the sprite
    # @param zoom [Float]
    def zoom=(zoom)
      super
    end

    # Set the zoom_x of the sprite
    # @param zoom [Float]
    def zoom_x=(zoom)
      super
    end

    # Set the zoom_y of the sprite
    # @param zoom [Float]
    def zoom_y=(zoom)
      super
    end

    # Set the position of the sprite
    # @param x [Numeric]
    # @param y [Numeric]
    # @return [self]
    def set_position(x, y)
      super
    end

    # Set the y position of the sprite
    # @param y [Numeric]
    def y=(y)
      super
    end

    # Set the x position of the sprite
    # @param x [Numeric]
    def x=(x)
      super
    end

    # Set the opacity of the sprite
    # @param opacity [Integer]
    def opacity=(opacity)
      super
    end

    # Set the bitmap of the sprite
    # @param bitmap [Texture]
    def bitmap=(bitmap)
      super
    end

    # Set the visibility of the sprite
    # @param visible [Boolean]
    def visible=(visible)
      super
    end

    # Set the z of the sprite
    # @param z [Numeric]
    def z=(z)
      super
    end

    def create_shadow
    end
  end
end
