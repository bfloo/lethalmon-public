module UI
  class TerrainSprite
    # Class that describes the Misty Terrain animation
    # Soft pink/lavender mist wisps drift inward slowly from all edges
    class MistyTerrainAnimation < ParticleTerrainAnimation
      # ── Tuneable constants ───────────────────────────────────────────────────
      VEIL_COLOR          = [246, 197, 220, 46].freeze  # lavender, very transparent
      VEIL_FADE_DURATION  = 0.5   # slower fade for mist
      VEIL_HOLD_DURATION  = 0.5
      PARTICLE_COUNT      = 26
      PARTICLE_DURATION   = 1.4   # slower drift for a dreamy feel
      PARTICLE_OPACITY_IN = 180   # softer than other terrains
      PARTICLE_INWARD     = 50
      PARTICLE_ZOOM       = 0.30  # slightly larger for misty blobs
      SPAWN_SPREAD        = 1.0
      BITMAP_PATH         = 'terrain/misty_particle'
      # ────────────────────────────────────────────────────────────────────────

      private

      # Gentle zoom pulse for a wispy feel
      # @return [Array<Yuki::Animation::TimedAnimation>]
      def particle_motion(sprite, start_x, start_y, end_x, end_y)
        super << Yuki::Animation.scalar(particle_duration, sprite, :zoom=, particle_zoom, particle_zoom * 1.4)
      end

      # Misty terrain: particles from all four edges equally
      # @return [Array<Integer>] [start_x, start_y, end_x, end_y]
      def border_trajectory
        width = @viewport.rect.width
        height = @viewport.rect.height

        case rand(4)
        when 0 # top
          x = rand(width)
          [x, 0, x + rand(-12..12), particle_inward]
        when 1 # bottom
          x = rand(width)
          [x, height, x + rand(-12..12), height - particle_inward]
        when 2 # left
          y = rand(height)
          [0, y, particle_inward, y + rand(-12..12)]
        else # right
          y = rand(height)
          [width, y, width - particle_inward, y + rand(-12..12)]
        end
      end
    end

    register(:misty_terrain, MistyTerrainAnimation)
  end
end
