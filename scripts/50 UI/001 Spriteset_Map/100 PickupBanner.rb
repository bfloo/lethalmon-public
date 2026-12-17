# Accroche le bandeau de ramassage au spriteset de la map : il vit dans le viewport d'interface,
# au-dessus de la map, et se dispose tout seul une fois son animation finie.
module SpritesetMapPickupBannerPatch
  def init_or_reload_sprites
    super
    dispose_pickup_banner
  end

  def dispose_sprites
    dispose_pickup_banner
    super
  end

  def update_sprites
    super
    update_pickup_banner
  end

  # Affiche un bandeau, en remplaçant celui en cours s'il y en a un (deux ramassages coup sur
  # coup rejouent l'animation au lieu de superposer deux bandeaux).
  #
  # @param text [String] libellé affiché
  # @param item [Symbol, nil] db_symbol de l'objet dont afficher l'icône
  # @return [void]
  def show_pickup_banner(text, item = nil)
    dispose_pickup_banner
    @pickup_banner = UI::PickupBanner.new(@viewport2, text, item)
  end

  # @return [void]
  def dispose_pickup_banner
    return unless @pickup_banner

    @pickup_banner.dispose
    @pickup_banner = nil
  end

  # @return [void]
  def update_pickup_banner
    return unless @pickup_banner

    @pickup_banner.update
    dispose_pickup_banner if @pickup_banner.done?
  end
end

Spriteset_Map.prepend(SpritesetMapPickupBannerPatch)
