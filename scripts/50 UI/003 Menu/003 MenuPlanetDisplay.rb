module UI
  # Animated illustration of the planet currently explored, shown in the main menu
  # in the slot left empty when the PC button is hidden (see GamePlay::Menu#create_planet_display).
  class MenuPlanetDisplay < SpriteStack
    # Folder (under graphics/interface) containing the planet spritesheets
    FOLDER = 'planets'
    # Spritesheet used when no dedicated asset exists yet for the current zone
    FALLBACK_ASSET = 'zone_55'
    # Spritesheet layout: 5 columns x 4 rows => 20 frames, each frame 80x80
    FRAME_COLUMNS = 8
    FRAME_ROWS = 8
    # Number of game frames (60fps) a single animation frame stays on screen before advancing
    FRAME_DURATION = 20
    RING_PLANETS = ["planets/zone_38", "planets/zone_39"]

    # @param viewport [Viewport]
    # @param x [Integer] x position of the display
    # @param y [Integer] y position of the display
    # @param asset_name [String, Symbol] db_symbol of the current zone, used to find "planets/<asset_name>"
    # @param planet_name [String] name displayed under the illustration
    def initialize(viewport, x, y, asset_name, planet_name)
      super(viewport, x, y)
      @frame_index = 0
      @frame_counter = 0
      create_sprites(asset_name, planet_name)
    end

    # Advance the looping animation by one game frame
    def update
      return unless visible

      @frame_counter += 1
      return if @frame_counter < FRAME_DURATION

      @frame_counter = 0
      @frame_index = (@frame_index + 1) % (FRAME_COLUMNS * FRAME_ROWS)
      @icon.select(@frame_index % FRAME_COLUMNS, @frame_index / FRAME_COLUMNS)
    end

    private

    def create_sprites(asset_name, planet_name)
      filename = "#{FOLDER}/#{asset_name}"
      filename = "#{FOLDER}/#{FALLBACK_ASSET}" unless RPG::Cache.interface_exist?(filename)
      puts filename
      if RING_PLANETS.include?(filename.to_s)
        @icon = add_sprite(-25, 0, filename, FRAME_COLUMNS, FRAME_ROWS, type: SpriteSheet)
      else
        @icon = add_sprite(-10, 0, filename, FRAME_COLUMNS, FRAME_ROWS, type: SpriteSheet)
      end
      @icon.select(0, 0)
      add_text(-13, 66, 80, 23, planet_name.to_s, 1, 1, color: 9)
    end
  end
end
