module GamePlay
  # Scene for reviewing and selecting a previously visited planet dungeon
  class PlanetLog < BaseCleanUpdate::FrameBalanced
    include UI::PlanetLog

    # @return [UI::PlanetLogBase] the base UI
    attr_reader :base_ui
    # @return [UI::PlanetLog::Composition] the UI composition
    attr_reader :composition

    def initialize
      super()
      @running = true
    end

    # Update the scene graphics each frame
    def update_graphics
      @base_ui.update_background_animation
      @composition.update
    end

    private

    # Create all graphical elements for the scene
    def create_graphics
      create_viewport
      create_base_ui
      create_composition
      Graphics.sort_z
    end

    # Create the base UI with control button texts
    def create_base_ui
      @base_ui = UI::PlanetLogBase.new(@viewport, button_texts)
    end

    # Create the main UI composition
    def create_composition
      @composition = Composition.new(@viewport)
    end

    # Shortcut for Planet Log text lookups
    # @param text_id [Integer]
    # @return [String]
    def planet_log_text(text_id)
      return ext_text(TEXT_FILE_ID, text_id)
    end

    # @return [Array<String, nil>] the button label texts (A=Confirm, B=Quit)
    def button_texts
      return [planet_log_text(0), nil, nil, planet_log_text(1)]
    end
  end
end

GamePlay.planet_log_class = GamePlay::PlanetLog
