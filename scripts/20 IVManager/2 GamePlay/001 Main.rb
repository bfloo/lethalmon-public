module GamePlay
  # Scene for managing Pokemon IVs
  class IVManager < BaseCleanUpdate::FrameBalanced
    include UI::IVManager

    # @return [UI::IVManagerBase] the base UI
    attr_reader :base_ui
    # @return [UI::IVManager::Composition] the UI composition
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
      @base_ui = UI::IVManagerBase.new(@viewport, button_texts)
    end

    # Create the main UI composition
    def create_composition
      @composition = Composition.new(@viewport)
    end

    # Shortcut for IV Manager text lookups
    # @param text_id [Integer]
    # @return [String]
    def iv_text(text_id)
      return ext_text(TEXT_FILE_ID, text_id)
    end

    # @return [Array<String, nil>] the button label texts (A=Max, X=Min, Y=Validate, B=Quit)
    def button_texts
      return [iv_text(0), iv_text(1), iv_text(2), iv_text(3)]
    end
  end
end

GamePlay.iv_manager_class = GamePlay::IVManager