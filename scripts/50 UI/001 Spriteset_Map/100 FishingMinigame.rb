# Affiche le minijeu de pêche en cours (Fishing.current_minigame) au-dessus de la map
module SpritesetMapFishingMinigamePatch
  def init_or_reload_sprites
    super
    dispose_fishing_minigame
  end

  def dispose_sprites
    dispose_fishing_minigame
    super
  end

  def update_sprites
    super
    update_fishing_minigame
  end

  def update_fishing_minigame
    minigame = Fishing.current_minigame
    dispose_fishing_minigame if @fishing_minigame && @fishing_minigame.minigame != minigame
    return unless minigame

    @fishing_minigame ||= UI::FishingMinigame.new(@viewport2, minigame)
    @fishing_minigame.update
  end

  def dispose_fishing_minigame
    return unless @fishing_minigame

    @fishing_minigame.dispose
    @fishing_minigame = nil
  end
end

Spriteset_Map.prepend(SpritesetMapFishingMinigamePatch)
