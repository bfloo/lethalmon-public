module SpritesetMapDungeonTimer
  def init_or_reload_sprites
    super
    refresh_dungeon_timer
  end

  def update_sprites
    super
    refresh_dungeon_timer
    @dungeon_timer_hud&.update
  end

  def dispose_sprites
    dispose_dungeon_timer
    super
  end

  # Capture de la map sans le timer (sinon il apparaît en double pendant la transition de combat)
  def snap_to_bitmaps
    return super unless @dungeon_timer_hud

    @dungeon_timer_hud.visible = false
    bitmaps = super
    @dungeon_timer_hud.visible = true
    @dungeon_timer_hud.update
    return bitmaps
  end

  # Crée ou supprime l'affichage selon que le timer tourne
  def refresh_dungeon_timer
    if DungeonTimer.active?
      @dungeon_timer_hud ||= UI::DungeonTimerHUD.new(@viewport2)
    elsif @dungeon_timer_hud
      dispose_dungeon_timer
    end
  end

  def dispose_dungeon_timer
    @dungeon_timer_hud&.dispose
    @dungeon_timer_hud = nil
  end
end

Spriteset_Map.prepend(SpritesetMapDungeonTimer)
