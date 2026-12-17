module SpritesetMapFragmentMegaStonePatch
  attr_reader :viewport2
  attr_accessor :fragment_stone_ui

  # Affichage différé : si add_fragment est appelé hors d'une Scene_Map
  # (typiquement pendant un combat), on mémorise la demande ici et le
  # spriteset de la map l'honore dès qu'il tourne à nouveau.
  class << self
    attr_accessor :pending
  end

  def init_or_reload_sprites(*args, **kwargs)
    super
    dispose_fragment
  end

  def dispose_sprites(*args, **kwargs)
    dispose_fragment
    super
  end

  def update_sprites(*args, **kwargs)
    super
    show_fragment_ui if SpritesetMapFragmentMegaStonePatch.pending
    update_fragment
  end

  def show_fragment_ui
    SpritesetMapFragmentMegaStonePatch.pending = false
    dispose_fragment if fragment_stone_ui # Si déjà affiché, on dispose et rejoue
    self.fragment_stone_ui = UI::FragmentMegaStone.new(viewport2)
  end

  def dispose_fragment
    return unless fragment_stone_ui

    fragment_stone_ui.dispose
    self.fragment_stone_ui = nil
  end

  def update_fragment
    return unless fragment_stone_ui

    fragment_stone_ui.update
    dispose_fragment if fragment_stone_ui.done?
  end
end

Spriteset_Map.prepend(SpritesetMapFragmentMegaStonePatch)


class Interpreter
  # Donne le fragment et affiche l'UI. L'item et le son sont indépendants
  # de la scène ; l'UI a besoin de la map, donc on diffère si on est en combat.
  def add_fragment
    $bag.add_item(:mega_stone_fragment)
    Audio.se_play("audio/se/se_getfragment")

    if $scene.is_a?(Scene_Map)
      $scene.spriteset.show_fragment_ui
    else
      SpritesetMapFragmentMegaStonePatch.pending = true
    end
    delete_this_event_forever
  end
end
