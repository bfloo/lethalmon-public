module UI
  module MoveTeaching
    # Bottom option bar of the Skill Learn scene (same style as the menu option bar)
    class OptionBar < SpriteStack
      # X coordinate of the toggle pill (same right margin as the menu Y pill)
      PILL_X = 224
      # Y coordinate of the toggle pill (19px tall -> flush with the screen bottom)
      PILL_Y = 221

      # Create the option bar
      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport)
        create_sprites
        self.mode = :moves
      end

      # Update the toggle button label according to the shown page
      # @param mode [Symbol] :moves (learning page shown) or :stats (stats page shown)
      def mode=(mode)
        @toggle_text.text = mode == :stats ? moves_label : stats_label
      end

      # Tell if the mouse is over the toggle pill
      # @return [Boolean]
      def toggle_button_mouse_in?
        return @toggle_pill.simple_mouse_in?
      end

      private

      def create_sprites
        # 'buttons' (76px) rather than 'buttons_en' (52px): "Attaques" doesn't fit the narrow pill
        @toggle_pill = add_sprite(PILL_X, PILL_Y, 'buttons_skill')
        with_font(20) do
          # Centered in the pill because the label width changes with the mode
          @toggle_text = add_text(PILL_X, PILL_Y - 1, 76, 23, '', 1, color: 32)
          @toggle_text.draw_shadow = false
        end
        # GamePlay:: qualification required: bare MoveTeaching:: resolves to this UI module
        key = GamePlay::MoveTeaching::STATS_TOGGLE_KEY
        add_sprite(PILL_X + 1, PILL_Y + 1, NO_INITIAL_IMAGE, key, type: Android.android_ui_shortcut)
      end

      # Label shown while on the learning page
      # @return [String]
      def stats_label
        return 'Stats'
      end

      # Label shown while on the stats page
      # @return [String]
      def moves_label
        return ext_text(9009, 0)
      end
    end
  end
end
