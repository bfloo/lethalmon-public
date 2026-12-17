module UI
  module Storage
    # Stack responsive of showing a party
    class PartyStack < UI::SpriteStack
      def create_arrows
        @left_arrow = add_sprite(214, 38, NO_INITIAL_IMAGE, :L2, type: Android.android_ui_shortcut).set_z(2)
        @right_arrow = add_sprite(301, 38, NO_INITIAL_IMAGE, :R2, type: Android.android_ui_shortcut).set_z(2)
      end
    end
  end
end
