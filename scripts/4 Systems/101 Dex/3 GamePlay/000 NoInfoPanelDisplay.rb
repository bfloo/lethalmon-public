module GamePlay
  # Panneau plein écran montré à la place des détails quand la créature affichée
  # n'a jamais été capturée. Partagé par les deux scènes qui montrent une fiche,
  # chacune appelant `refresh_no_info_panel` depuis sa propre couture.
  module NoInfoPanelDisplay
    private

    # Create the shared creature page (face + info panel + description)
    def create_creature_page
      super
      @no_info_panel = UI::Dex::NoInfoPanel.new(@viewport)
      @no_info_panel.visible = false
    end

    # @param showing_creature_page [Boolean] vrai quand une fiche est à l'écran
    def refresh_no_info_panel(showing_creature_page)
      no_info = showing_creature_page && !@presenter.caught?(@pokemon)
      @no_info_panel.visible = no_info
      @creature_page.details_visible = false if no_info
    end
  end
end
