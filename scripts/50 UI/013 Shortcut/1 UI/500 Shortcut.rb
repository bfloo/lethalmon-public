module UI
  # UI component that shows a shortcut item
  class ShortcutElement < SpriteStack
    def create_key
      add_sprite(168, 9, nil, @key, type: Android.android_ui_shortcut)
    end
  end
end
