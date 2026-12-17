module UI
  class TerrainSprite
    # Base class for every particle based terrain animation.
    #
    # A terrain animation is a looping sequence: a coloured veil pulses over the
    # battle while particles spawn on the screen edges and drift inward before
    # fading out. TerrainSprite#update restarts the loop as long as the terrain
    # is active.
    #
    # A subclass only has to:
    #   - override the tuneable constants it cares about,
    #   - implement #border_trajectory (where particles spawn and where they go),
    #   - optionally override #particle_motion to add rotation, zoom pulse, ...
    #   - call `register(:my_terrain, MyTerrainAnimation)`.
    #
    # Sprites are pooled: they are created once when the terrain becomes active
    # and reused on every loop, until the terrain ends.
    class ParticleTerrainAnimation < TerrainSprite
      # ── Tuneable constants (override in subclasses) ─────────────────────────
      # RGBA colour of the veil. The alpha component is used as the peak opacity
      # of the veil sprite.
      VEIL_COLOR = [255, 255, 255, 0].freeze
      # Duration of the veil fade in / fade out (seconds)
      VEIL_FADE_DURATION = 0.3
      # Duration the veil stays at its peak opacity (seconds)
      VEIL_HOLD_DURATION = 0.3
      # z of the veil sprite (right below the particles)
      VEIL_Z = 1049
      # Number of pooled particle sprites
      PARTICLE_COUNT = 28
      # Duration of one particle drift (seconds)
      PARTICLE_DURATION = 1.0
      # Opacity at birth (fully visible on the edge)
      PARTICLE_OPACITY_IN = 200
      # How many pixels inward the particle travels before fading out
      PARTICLE_INWARD = 50
      # Zoom applied to each particle sprite
      PARTICLE_ZOOM = 0.2
      # z of the particle sprites
      PARTICLE_Z = 1050
      # Fraction of PARTICLE_DURATION used to stagger the particle spawns
      SPAWN_SPREAD = 0.8
      # Path to the particle bitmap (inside Graphics/Animations/)
      BITMAP_PATH = nil
      # ────────────────────────────────────────────────────────────────────────

      class << self
        # Get the 1x1 texture filled with this animation's veil colour.
        # Memoized per class (each terrain has its own colour) and rebuilt if the
        # texture ever gets disposed, following the UI::Plane.texture pattern.
        # @return [Texture]
        def veil_texture
          if !@veil_texture || @veil_texture.disposed?
            red, green, blue = *self::VEIL_COLOR
            @veil_texture = Texture.new(1, 1)
            image = Image.new(1, 1)
            image.fill_rect(0, 0, 1, 1, Color.new(red, green, blue, 255))
            image.copy_to_bitmap(@veil_texture)
            image.dispose
          end
          return @veil_texture
        end
      end

      # @param viewport [Viewport] viewport the sprites are displayed in
      # @param scene [Battle::Scene] battle scene owning the animation
      # @param terrain [Symbol] db_symbol of the terrain
      def initialize(viewport, scene, terrain)
        super(viewport, scene)
        @db_symbol = terrain
        @particle_sprites = []
        @veil_sprite = nil
      end

      # Update the animation.
      # Overrides TerrainSprite#update: a concrete animation only drives its own
      # handler, it never manages another animation nor restarts itself.
      # @return [void]
      def update
        @animation_handler.update
      end

      # Entry point, called once by TerrainSprite#show_terrain_animation
      # @return [void]
      def terrain_animation
        create_sprites
        start_animation
      end

      # Called by TerrainSprite#update when the loop is done and the terrain is
      # still active. Reuses the pooled sprites instead of recreating them.
      # @return [void]
      def restart_loop
        start_animation
      end

      # Dispose every sprite owned by the animation (terrain is over)
      # @return [void]
      def dispose_sprites
        @animation_handler.clear
        @particle_sprites.each { |sprite| sprite.dispose unless sprite.disposed? }
        @particle_sprites.clear
        @veil_sprite.dispose if @veil_sprite && !@veil_sprite.disposed?
        @veil_sprite = nil
      end

      private

      # Create the veil and the particle pool, once per terrain activation
      # @return [void]
      def create_sprites
        return unless @particle_sprites.empty?

        create_veil_sprite
        create_particle_sprites
        @viewport.sort_z
      end

      # Create the full screen veil sprite (a 1x1 coloured texture stretched to
      # the viewport). Using a dedicated sprite instead of @viewport.color keeps
      # the tint local to this animation.
      # @return [void]
      def create_veil_sprite
        @veil_sprite = Sprite.new(@viewport)
        @veil_sprite.bitmap = self.class.veil_texture
        @veil_sprite.zoom_x = @viewport.rect.width
        @veil_sprite.zoom_y = @viewport.rect.height
        @veil_sprite.opacity = 0
        @veil_sprite.z = veil_z
      end

      # Create the pool of particle sprites
      # @return [void]
      def create_particle_sprites
        particle_count.times do
          sprite = ShaderedSprite.new(@viewport)
          sprite.bitmap = RPG::Cache.animation(bitmap_path)
          sprite.set_origin(sprite.width / 2, sprite.height / 2)
          sprite.zoom = particle_zoom
          sprite.opacity = 0
          sprite.z = particle_z
          @particle_sprites << sprite
        end
      end

      # Build and start one iteration of the looping animation
      # @return [void]
      def start_animation
        particles = @particle_sprites.map { |sprite| single_particle_animation(sprite) }
        animation = Yuki::Animation.parallel(veil_animation, Yuki::Animation.parallel(*particles))
        animation.start
        @animation_handler[:terrain] = animation
      end

      # Build the animation of a single particle: wait, reset, then drift
      # @param sprite [ShaderedSprite]
      # @return [Yuki::Animation::Player]
      def single_particle_animation(sprite)
        ya = Yuki::Animation
        start_x, start_y, end_x, end_y = border_trajectory

        ya.player(
          ya.wait(rand * particle_duration * spawn_spread),
          *particle_reset_commands(sprite, start_x, start_y),
          ya.parallel(*particle_motion(sprite, start_x, start_y, end_x, end_y))
        )
      end

      # Commands resetting a pooled sprite to its birth state. Mandatory since
      # sprites are reused across loops and #particle_motion may alter their
      # angle or zoom.
      # @param sprite [ShaderedSprite]
      # @param start_x [Integer]
      # @param start_y [Integer]
      # @return [Array<Yuki::Animation::ResolverObjectCommand>]
      def particle_reset_commands(sprite, start_x, start_y)
        ya = Yuki::Animation

        [
          ya.send_command_to(sprite, :set_position, start_x, start_y),
          ya.send_command_to(sprite, :zoom=, particle_zoom),
          ya.send_command_to(sprite, :angle=, 0),
          ya.send_command_to(sprite, :opacity=, particle_opacity_in)
        ]
      end

      # Animations played in parallel on a particle. Override to add rotation,
      # zoom pulse, etc. The first element drives the parallel player.
      # @param sprite [ShaderedSprite]
      # @param start_x [Integer]
      # @param start_y [Integer]
      # @param end_x [Integer]
      # @param end_y [Integer]
      # @return [Array<Yuki::Animation::TimedAnimation>]
      def particle_motion(sprite, start_x, start_y, end_x, end_y)
        ya = Yuki::Animation

        [
          ya.move(particle_duration, sprite, start_x, start_y, end_x, end_y),
          ya.scalar(particle_duration, sprite, :opacity=, particle_opacity_in, 0)
        ]
      end

      # Pulse the veil over the battle
      # @return [Yuki::Animation::Player]
      def veil_animation
        ya = Yuki::Animation
        peak = veil_peak_opacity

        ya.player(
          ya.scalar(veil_fade_duration, @veil_sprite, :opacity=, 0, peak),
          ya.wait(veil_hold_duration),
          ya.scalar(veil_fade_duration, @veil_sprite, :opacity=, peak, 0)
        )
      end

      # Compute where a particle spawns and where it drifts to.
      # @return [Array<Integer>] [start_x, start_y, end_x, end_y]
      def border_trajectory
        raise NotImplementedError, "#{self.class} must implement #border_trajectory"
      end

      # ── Constant readers ────────────────────────────────────────────────────
      # Read through self.class so that a subclass constant wins: a bare constant
      # in a method defined here would always resolve to this class' own value.

      # @return [Integer]
      def particle_count
        return self.class::PARTICLE_COUNT
      end

      # @return [Float]
      def particle_duration
        return self.class::PARTICLE_DURATION
      end

      # @return [Integer]
      def particle_opacity_in
        return self.class::PARTICLE_OPACITY_IN
      end

      # @return [Integer]
      def particle_inward
        return self.class::PARTICLE_INWARD
      end

      # @return [Float]
      def particle_zoom
        return self.class::PARTICLE_ZOOM
      end

      # @return [Integer]
      def particle_z
        return self.class::PARTICLE_Z
      end

      # @return [Float]
      def spawn_spread
        return self.class::SPAWN_SPREAD
      end

      # @return [String]
      def bitmap_path
        return self.class::BITMAP_PATH
      end

      # @return [Integer]
      def veil_peak_opacity
        return self.class::VEIL_COLOR[3]
      end

      # @return [Float]
      def veil_fade_duration
        return self.class::VEIL_FADE_DURATION
      end

      # @return [Float]
      def veil_hold_duration
        return self.class::VEIL_HOLD_DURATION
      end

      # @return [Integer]
      def veil_z
        return self.class::VEIL_Z
      end
    end
  end
end
