# Accroche le bandeau de tuto de glissade au spriteset de la map, sur le même principe que le
# bandeau de ramassage (100 PickupBanner.rb) : viewport d'interface, au-dessus de la map.
module SpritesetMapSlideMoveTutorialBannerPatch
  def init_or_reload_sprites
    super
    dispose_slide_move_tutorial_banner
  end

  def dispose_sprites
    dispose_slide_move_tutorial_banner
    super
  end

  def update_sprites
    super
    update_slide_move_tutorial_banner
  end

  # Affiche le bandeau de tuto, en remplaçant celui en cours s'il y en a un.
  #
  # @param text [String] libellé affiché entre les deux touches
  # @return [void]
  def show_slide_move_tutorial_banner(text)
    dispose_slide_move_tutorial_banner
    @slide_move_tutorial_banner = UI::SlideMoveTutorialBanner.new(@viewport2, text)
  end

  # @return [void]
  def dispose_slide_move_tutorial_banner
    return unless @slide_move_tutorial_banner

    @slide_move_tutorial_banner.dispose
    @slide_move_tutorial_banner = nil
  end

  # @return [void]
  def update_slide_move_tutorial_banner
    return unless @slide_move_tutorial_banner

    @slide_move_tutorial_banner.update
    dispose_slide_move_tutorial_banner if @slide_move_tutorial_banner.done?
  end
end

Spriteset_Map.prepend(SpritesetMapSlideMoveTutorialBannerPatch)
