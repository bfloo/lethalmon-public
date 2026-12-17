module UI
  module Storage
    # Stack responsive of showing the full PC UI
    class Composition < UI::SpriteStack

      private

      def create_stack
        create_frame_split
        create_box_stack
        create_frames
        create_modes
        create_win_txt
        create_arrows
        create_party_stack
        create_summary
        create_cursor
      end

      def create_win_txt
        @win_txt = add_sprite(0, 217, 'pc/win_txt').set_z(30)
        @win_txt.visible = false
        # @type [UserInput]
        @win_txt_input = push_sprite(UserInput.new(0, @viewport, 2, 217, 200, 23, ''))
        @win_txt_input.z = 30
        @win_txt_input.visible = false
        @R2 = add_sprite(69, 1, NO_INITIAL_IMAGE, :R, type: Android.android_ui_shortcut)
        @L2 = add_sprite(10, 1, NO_INITIAL_IMAGE, :L, type: Android.android_ui_shortcut)
        @R2.z = 31
        @L2.z = 31
      end

      def create_frame_split
        @frame_split = add_sprite(207, 25, 'pc/frame_split').set_z(33)
        @frame_split_horizontal = add_sprite(0, 0, 'pc/frame_split_horizontal').set_z(250)
      end

      def create_frames
        puts "create frame"
        add_background('pc/frame').set_z(34)
        @text = UI::SpriteStack.new(@viewport)
        @text.add_text(239, 5, 0, 16, ext_text(1, 39), 1, 1, color: 32)
        @text.z = 35
      end
    end
  end
end
