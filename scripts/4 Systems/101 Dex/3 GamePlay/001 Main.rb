module GamePlay
  # Surcharges d'apparence de l'écran Pokédex.
  class Dex
    private

    # Create the base ui
    def create_base_ui
      btn_texts = button_texts
      @base_ui = UI::SummaryUI.new(@viewport, btn_texts, [UI::GenericBase::DEFAULT_KEYS] * btn_texts.size)
      @ctrl = @base_ui.ctrl
      create_frame_title
    end

    # Pose le titre « Pokédex » en haut de l'écran (valeurs expliquées dans le README, section « Le titre de l'écran »).
    def create_frame_title
      @frame_title = Text.new(0, @viewport, 239, 3, 0, 16, ext_text(150_005, 5), 1, 1, 32) # Pokédex
      @frame_title.z = 32
    end
  end

  # Monte l'overlay « non capturé » sur l'écran Pokédex et pilote sa visibilité.
  module Dex::NoInfoPanelMount
    include NoInfoPanelDisplay

    private

    # Change the state of the Interface
    # @param state [Integer] the id of the state
    def change_state(state)
      super
      refresh_no_info_panel(info_state?)
    end
  end

  Dex.prepend(Dex::NoInfoPanelMount)

  class Dex
    # Remplace la carte du monde, dont l'écran est retiré du Pokédex. Le moteur
    # continue de lui parler, notamment hors de toute garde d'état, mais plus
    # aucune carte n'est construite.
    class AbsentWorldMap
      # @param value [Boolean]
      def visible=(value); end

      # @param pokemon [PFM::Pokemon]
      def set_pokemon(pokemon); end

      def update; end

      def on_toggle_zoom; end

      def on_next_worldmap; end
    end

    # Retire la construction de la carte du monde, que le moteur bâtissait à
    # chaque ouverture pour un écran devenu inatteignable.
    module WorldMapRemoved
      private

      # Create the worldmap ui
      def create_worldmap
        @pokemon_worldmap = AbsentWorldMap.new
      end
    end

    prepend WorldMapRemoved
  end
end
