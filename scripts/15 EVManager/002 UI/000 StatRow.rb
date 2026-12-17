module UI
  module EVManager
    # Single stat row displaying a label, bordered bar track, filled bar, and numeric EV value
    # Layout inside 180x18 row:
    #   |6px| label 28px |6px| [track 100px (border 1px + bar 98px)] |6px| value 28px |6px|
    class StatRow < SpriteStack
      # @param viewport [Viewport]
      # @param x [Integer] base x position
      # @param y [Integer] base y position
      # @param stat_index [Integer] index 0-5 in STAT_KEYS
      def initialize(viewport, x, y, stat_index)
        super(viewport, x, y, default_cache: :interface)
        @stat_index = stat_index
        @stat_rgb = STAT_COLORS_RGB[stat_index]
        create_row_graphics
        self.selected = false
      end

      # Check if the mouse is hovering this row
      # @return [Boolean]
      def hovered?
        return @background.simple_mouse_in?
      end

      # Compute an EV value from the mouse X position on the bar track
      # @return [Integer, nil] the EV value or nil if not hovering the bar
      def ev_from_mouse_position
        return nil unless @bar_track.simple_mouse_in?

        mouse_x, _mouse_y = @bar_track.translate_mouse_coords
        ratio = mouse_x.to_f / STAT_BAR_MAX_WIDTH
        return (ratio.clamp(0.0, 1.0) * Configs.stats.max_stat_ev).round
      end

      # Toggle visual selection state
      # @param value [Boolean]
      def selected=(value)
        @selected = value
        @background.set_rect_div(value ? 1 : 0, 0, 2, 1)
      end

      # Update the displayed EV value and bar width
      # @param ev [Integer] the current EV value
      def update_value(ev)
        @value_text.text = ev.to_s
        max_ev = Configs.stats.max_stat_ev
        if ev > 0
          @bar.src_rect.width = (ev.to_f / max_ev * STAT_BAR_MAX_WIDTH).ceil
          @bar.visible = true
        else
          @bar.src_rect.width = 0
          @bar.visible = false
        end
      end

      private

      def create_row_graphics
        # Background spritesheet (normal | selected, side by side)
        @background = add_sprite(0, 0, 'ev_manager/stat_row')
        @background.set_rect_div(0, 0, 2, 1)

        # Stat label (6px left padding)
        @label_text = add_text(6, 1, 28, 16, EVManager.stat_labels[@stat_index], 0, nil, color: 10)
        apply_stat_color(@label_text)

        # Bordered bar track (wider now without arrows)
        @bar_track = add_sprite(40, 5, 'ev_manager/stat_bar_track')

        # Colored EV bar (1px inside track border)
        @bar = add_sprite(41, 6, 'ev_manager/stat_bar')
        @bar.src_rect.set(0, @stat_index * STAT_BAR_HEIGHT, 0, STAT_BAR_HEIGHT)
        @bar.visible = false

        # Numeric value (right-aligned)
        @value_text = add_text(146, 1, 28, 16, '0', 2, nil, color: 10)
        apply_stat_color(@value_text)
      end

      # Apply the exact stat RGB color to a Text object
      # @param text [Text] the text to colorize
      def apply_stat_color(text)
        text.fill_color = Color.new(@stat_rgb[0], @stat_rgb[1], @stat_rgb[2])
        text.outline_color = Color.new(@stat_rgb[0] / 3, @stat_rgb[1] / 3, @stat_rgb[2] / 3)
      end
    end
  end
end
