module UI
  # Class responsible for managing terrain animations in the battle scene.
  # Unlike WeatherSprite, terrain animations loop continuously as long as the
  # terrain is active. The animation is triggered on terrain change and stops
  # when the terrain returns to :none.
  #
  # This class is both the manager (held by Battle::Visual) and the base class of
  # the concrete animations, following the UI::WeatherSprite convention of the
  # engine. See UI::TerrainSprite::ParticleTerrainAnimation for the base every
  # concrete terrain animation actually derives from.
  class TerrainSprite
    # Animation handler for the terrain animations
    # @return [Yuki::Animation::Handler{ Symbol => Yuki::Animation::TimedAnimation }]
    attr_reader :animation_handler

    # Symbol representing the current terrain
    # @return [Symbol]
    attr_reader :db_symbol

    # Currently active terrain animation instance
    # @return [TerrainSprite, nil]
    attr_reader :current_terrain_animation

    # Registry of terrain-specific classes
    @registered_terrains = {}

    class << self
      # Registers a new terrain class
      # @param db_symbol [Symbol] The terrain type (e.g., :electric_terrain, :grassy_terrain)
      # @param klass [Class<TerrainSprite>] The class responsible for handling this terrain type
      # @return [void]
      def register(db_symbol, klass)
        @registered_terrains[db_symbol] = klass
      end

      # Retrieves the registered class for a specific terrain
      # @param db_symbol [Symbol] The terrain type
      # @return [Class<TerrainSprite>, nil] nil if the terrain has no animation
      def registered_class(db_symbol)
        @registered_terrains[db_symbol]
      end
    end

    # Initializes the TerrainSprite
    # @param viewport [Viewport] The viewport where the sprites are displayed
    # @param scene [Battle::Scene] The battle scene instance
    def initialize(viewport, scene)
      @viewport = viewport
      @scene = scene
      @animation_handler = Yuki::Animation::Handler.new
      @db_symbol = :none
      @current_terrain_animation = nil
    end

    # Updates the TerrainSprite and the animation handler.
    # If the current animation loop is done and the terrain is still active, it
    # restarts it.
    # @return [void]
    def update
      @animation_handler.update
      @current_terrain_animation&.update
      return if @db_symbol == :none || !loop_done?

      @current_terrain_animation.restart_loop
    end

    # Checks if the current animation loop is finished
    # @return [Boolean]
    def loop_done?
      return true if @current_terrain_animation.nil?

      @current_terrain_animation.animation_handler.done?
    end

    # Displays the animation for a specific terrain type.
    # Stops any currently running terrain animation before starting the new one.
    # @param terrain [Symbol] The type of terrain animation to display
    # @return [void]
    def show_terrain_animation(terrain)
      stop_current_animation

      return if terrain == :none

      klass = self.class.registered_class(terrain)
      return unless klass

      @current_terrain_animation = klass.new(@viewport, @scene, terrain)
      @db_symbol = terrain
      @current_terrain_animation.terrain_animation
    end

    # Stops the current terrain animation and resets state
    # @return [void]
    def stop_current_animation
      @current_terrain_animation&.dispose_sprites
      @current_terrain_animation = nil
      @db_symbol = :none
    end
  end
end
