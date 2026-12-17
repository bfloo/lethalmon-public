module GamePlay
  # Scene for managing Pokemon EVs
  class EVManager < BaseCleanUpdate::FrameBalanced
    include UI::EVManager

    # @return [UI::EVManagerBase] the base UI
    attr_reader :base_ui
    # @return [UI::EVManager::Composition] the UI composition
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
      @base_ui = UI::EVManagerBase.new(@viewport, button_texts)
    end

    # Create the main UI composition
    def create_composition
      @composition = Composition.new(@viewport)
    end

    # Shortcut for EV Manager text lookups
    # @param text_id [Integer]
    # @return [String]
    def ev_text(text_id)
      return ext_text(TEXT_FILE_ID, text_id)
    end

    # @return [Array<String, nil>] the button label texts (A=Max, X=Min, Y=Validate, B=Quit)
    def button_texts
      return [ev_text(0), ev_text(1), ev_text(2), ev_text(3)]
    end
  end
end

GamePlay.ev_manager_class = GamePlay::EVManager
