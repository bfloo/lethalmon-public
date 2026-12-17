module UI
  class TerrainSprite
    # Class that describes the Psychic Terrain animation
    # Vivid purple/pink energy orbs spiral inward from the corners and edges
    class PsychicTerrainAnimation < ParticleTerrainAnimation
      # ── Tuneable constants ───────────────────────────────────────────────────
      VEIL_COLOR          = [224, 63, 224, 65].freeze   # deep purple, very transparent
      PARTICLE_COUNT      = 24
      PARTICLE_DURATION   = 1.0
      PARTICLE_OPACITY_IN = 210
      PARTICLE_INWARD     = 45
      PARTICLE_ZOOM       = 0.16
      SPAWN_SPREAD        = 0.7
      BITMAP_PATH         = 'terrain/psychic_particle'
      # Rotations a particle can perform during its drift (degrees)
      SPIN_ANGLES         = [180, 360].freeze
      # ────────────────────────────────────────────────────────────────────────

      private

      # Half or full spin for a psychic effect
      # @return [Array<Yuki::Animation::TimedAnimation>]
      def particle_motion(sprite, start_x, start_y, end_x, end_y)
        super << Yuki::Animation.rotation(particle_duration, sprite, 0, SPIN_ANGLES.sample)
      end

      # Psychic terrain: particles prefer the corners for a more dramatic look
      # @return [Array<Integer>] [start_x, start_y, end_x, end_y]
      def border_trajectory
        # 40% corners, 60% regular edges
        return corner_trajectory if rand(10) < 4

        edge_trajectory
      end

      # Spawn on a corner and drift toward the center
      # @return [Array<Integer>] [start_x, start_y, end_x, end_y]
      def corner_trajectory
        corner = rand(4)
        corner_x = corner.even? ? 0 : @viewport.rect.width
        corner_y = corner < 2 ? 0 : @viewport.rect.height
        offset_x = corner_x.zero? ? particle_inward : -particle_inward
        offset_y = corner_y.zero? ? particle_inward : -particle_inward

        [corner_x, corner_y, corner_x + offset_x + rand(-8..8), corner_y + offset_y + rand(-8..8)]
      end

      # Spawn on a random edge and drift inward
      # @return [Array<Integer>] [start_x, start_y, end_x, end_y]
      def edge_trajectory
        width = @viewport.rect.width
        height = @viewport.rect.height

        case rand(4)
        when 0 # top
          x = rand(width)
          [x, 0, x + rand(-10..10), particle_inward]
        when 1 # bottom
          x = rand(width)
          [x, height, x + rand(-10..10), height - particle_inward]
        when 2 # left
          y = rand(height)
          [0, y, particle_inward, y + rand(-10..10)]
        else # right
          y = rand(height)
          [width, y, width - particle_inward, y + rand(-10..10)]
        end
      end
    end

    register(:psychic_terrain, PsychicTerrainAnimation)
  end
end
