class Sprite_Character
  # Make the glow of the Celebi altars (graphics/characters/fx-celebi-altar_<moment>) shine: additive blend, and
  # centered on the tile of the event instead of resting on its bottom edge. Celebi appearing on an altar is raised.
  module CelebiAltarsGlow
    private

    def update_sprite_graphic
      super
      glow = @character_name.start_with?(CelebiAltars::GLOW_PREFIX)
      self.blend_type = glow ? 1 : 0
      return set_origin(@cw / 2, @ch - CelebiAltars::GLOW_OFFSET_Y) if glow

      set_origin(@cw / 2, @ch + CelebiAltars::CELEBI_OFFSET_Y) if celebi_on_altar?
    end

    # @return [Boolean] if the sprite is Celebi appearing on one of the moment altars (not the great altar)
    def celebi_on_altar?
      return false unless @character_name == CelebiAltars::CELEBI_CHARSET && @character.is_a?(Game_Event)

      return CelebiAltars.moments.include?(CelebiAltars.event_key(@character))
    end
  end

  prepend CelebiAltarsGlow
end
