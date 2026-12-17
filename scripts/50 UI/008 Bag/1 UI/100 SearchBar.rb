module UI
  module Bag
    # Class that shows a search bar
    class SearchBar < SpriteStack
      def create_shortcut_image
        if Android.android_platform?
          add_sprite(216, 1, NO_INITIAL_IMAGE, :A, type: UI::JKeyBinding)
        else
          add_sprite(216, 1, NO_INITIAL_IMAGE, Input::Keyboard::Enter, type: UI::KeyShortcut)
        end
      end
    end
  end
end
