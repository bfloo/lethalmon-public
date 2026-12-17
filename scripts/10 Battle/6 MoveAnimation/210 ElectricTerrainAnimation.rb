module UI
  class TerrainSprite
    # Class that describes the Electric Terrain animation
    # Yellow/blue electric sparks drift inward from all screen edges
    class ElectricTerrainAnimation < ParticleTerrainAnimation
      # ── Tuneable constants ───────────────────────────────────────────────────
      VEIL_COLOR          = [255, 230, 50, 40].freeze   # yellow, very transparent
      PARTICLE_COUNT      = 28
      PARTICLE_DURATION   = 0.9
      PARTICLE_OPACITY_IN = 220
      PARTICLE_INWARD     = 40
      PARTICLE_ZOOM       = 0.18
      BITMAP_PATH         = 'terrain/electric_particle'
      # ────────────────────────────────────────────────────────────────────────

      private

      # Electric terrain: particles from all four edges equally
      # @return [Array<Integer>] [start_x, start_y, end_x, end_y]
      def border_trajectory
        width = @viewport.rect.width
        height = @viewport.rect.height

        case rand(4)
        when 0 # top edge → drift downward
          x = rand(width)
          [x, 0, x + rand(-8..8), particle_inward]
        when 1 # bottom edge → drift upward
          x = rand(width)
          [x, height, x + rand(-8..8), height - particle_inward]
        when 2 # left edge → drift rightward
          y = rand(height)
          [0, y, particle_inward, y + rand(-8..8)]
        else # right edge → drift leftward
          y = rand(height)
          [width, y, width - particle_inward, y + rand(-8..8)]
        end
      end
    end

    register(:electric_terrain, ElectricTerrainAnimation)
  end
end
