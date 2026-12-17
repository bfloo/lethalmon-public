module UI
  class TerrainSprite
    # Class that describes the Grassy Terrain animation
    # Soft green leaf/petal particles rise upward from the bottom edge
    class GrassyTerrainAnimation < ParticleTerrainAnimation
      # ── Tuneable constants ───────────────────────────────────────────────────
      VEIL_COLOR          = [80, 200, 80, 35].freeze    # green, very transparent
      VEIL_FADE_DURATION  = 0.35
      VEIL_HOLD_DURATION  = 0.4
      PARTICLE_COUNT      = 30
      PARTICLE_DURATION   = 1.1
      PARTICLE_OPACITY_IN = 200
      PARTICLE_INWARD     = 55     # how far upward bottom particles rise
      PARTICLE_ZOOM       = 0.20
      SPAWN_SPREAD        = 0.9
      BITMAP_PATH         = 'terrain/grassy_particle'
      # ────────────────────────────────────────────────────────────────────────

      private

      # Leaves tumble while they rise
      # @return [Array<Yuki::Animation::TimedAnimation>]
      def particle_motion(sprite, start_x, start_y, end_x, end_y)
        super << Yuki::Animation.rotation(particle_duration, sprite, rand(-20..20), rand(-60..60))
      end

      # Grassy terrain: particles mainly rise from the bottom, with a few from sides
      # @return [Array<Integer>] [start_x, start_y, end_x, end_y]
      def border_trajectory
        width = @viewport.rect.width
        height = @viewport.rect.height
        # 60% bottom, 20% left, 20% right
        roll = rand(10)

        if roll < 6 # bottom edge → rise upward with slight horizontal drift
          x = rand(width)
          [x, height, x + rand(-20..20), height - particle_inward]
        elsif roll < 8 # left edge → drift inward + slightly up
          y = rand(height / 2) + (height / 2) # lower half only
          [0, y, particle_inward, y - rand(10..30)]
        else # right edge → drift inward + slightly up
          y = rand(height / 2) + (height / 2)
          [width, y, width - particle_inward, y - rand(10..30)]
        end
      end
    end

    register(:grassy_terrain, GrassyTerrainAnimation)
  end
end
