module GamePlay
  # Scene for selecting the two Pokemon to fuse, previewing the result and choosing inherited moves
  class Fusion < BaseCleanUpdate::FrameBalanced
    include UI::Fusion

    # @return [UI::FusionBase] the base UI
    attr_reader :base_ui
    # @return [UI::Fusion::Composition] the UI composition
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

    def create_graphics
      create_viewport
      create_base_ui
      create_composition
      Graphics.sort_z
    end

    def create_base_ui
      @base_ui = UI::FusionBase.new(@viewport, button_texts)
    end

    def create_composition
      @composition = UI::Fusion::Composition.new(@viewport)
    end

    # @return [Array<String, nil>] the button label texts — A activates whatever the cursor
    #   is on (Sélectionner/Retirer/Fusionner/le toggle IV-EV/un move), X/Y are unused
    def button_texts
      return [ext_text(TEXT_FILE_ID, 16), nil, nil, ext_text(TEXT_FILE_ID, 17)]
    end
  end
end

GamePlay.fusion_scene_class = GamePlay::Fusion
