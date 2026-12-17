module SpritesetMapLifesLeftPatch
  attr_reader :viewport2
  attr_accessor :lifes_left_ui
  def self.prepended(base)
    # Rien de particulier à déclarer ici
  end

  def init_or_reload_sprites(*args, **kwargs)
    super
    dispose_lifes_left
  end

  def dispose_sprites(*args, **kwargs)
    dispose_lifes_left
    super
  end

  def update_sprites(*args, **kwargs)
    super
    update_lifes_left
  end

  def dispose_lifes_left
    return unless lifes_left_ui

    lifes_left_ui.dispose
    self.lifes_left_ui = nil
  end

  def update_lifes_left
    return unless lifes_left_ui

    lifes_left_ui.update
    dispose_lifes_left if lifes_left_ui.done?
  end
end

Spriteset_Map.prepend(SpritesetMapLifesLeftPatch)


class Interpreter
  # Affiche l'UI LifesLeft
  def show_lifes_left
    spriteset = Scene_Map.from($scene).spriteset
    return if spriteset.lifes_left_ui # Si déjà affiché, on ne refait pas

    spriteset.lifes_left_ui = UI::LifesLeft.new(spriteset.viewport2)
  end
end
