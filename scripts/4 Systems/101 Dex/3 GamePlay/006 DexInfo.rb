module GamePlay
  # Surcharge d'apparence de la fiche Pokédex ouverte seule.
  class DexInfo
    private

    # Create the base ui (only the Cry (Y) and Back (B) control buttons are shown)
    def create_base_ui
      @base_ui = UI::SummaryUI.new(
        @viewport,
        [[nil, nil, ext_text(9000, 12), ext_text(9000, 9)]],
        [UI::GenericBase::DEFAULT_KEYS]
      )
      @ctrl = @base_ui.ctrl
      create_frame_title
    end

    # Pose le titre « Pokédex » en haut de l'écran.
    def create_frame_title
      @frame_title = Text.new(0, @viewport, 239, 3, 0, 16, ext_text(150_005, 5), 1, 1, 32) # Pokédex
      @frame_title.z = 32
    end
  end

  module DexInfo::NoInfoPanelMount
    include NoInfoPanelDisplay

    private

    # Render the creature in the face / info / description panels
    def refresh
      super
      refresh_no_info_panel(true)
    end
  end

  DexInfo.prepend(DexInfo::NoInfoPanelMount)
end
