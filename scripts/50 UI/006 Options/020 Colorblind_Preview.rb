module UI
  module Options
    # Live preview of the color-blind options ("Barre de PV" / "Marqueurs stats"),
    # drawn at the bottom of the description panel under the description text.
    # Palettes are defined in scripts/12 Options/103 Colorblind_Palettes.rb
    class ColorblindPreview
      # HP rates shown by the preview bars (high, mid and low HP levels)
      HP_RATES = [1, 0.4, 0.12].freeze
      # Position of the first preview bar inside the description panel
      HP_BAR_POSITION = [50, 98].freeze
      # Vertical space between two preview bars
      HP_BAR_SPACING = 12
      # Border and fill of the strip drawn behind each preview bar: same blue as the player battle bar
      # frame (battle/battlebar_actor), the frame the bar is the most likely to blend into
      HP_STRIP_COLORS = %w[22297B 4D5CFA].freeze
      # Strip margin around the bar
      HP_STRIP_MARGIN = 3
      # White card mimicking battle/stats_box behind the markers: [x, y, width, height]
      STAT_CARD_RECT = [10, 90, 140, 40].freeze
      # Border and fill of that card
      STAT_CARD_COLORS = %w[C8C8C8 FFFFFF].freeze
      # Stage shown by each previewed stat row (first rows of BattleInfoStats::STAGE_ROWS: attack, sp. attack)
      STAT_STAGES = [2, -3].freeze
      # Position of the first marker inside the description panel
      STAT_MARKER_POSITION = [84, 96].freeze

      # @param viewport [Viewport]
      # @param description [UI::Options::Description] panel the preview is drawn on
      def initialize(viewport, description)
        @viewport = viewport
        @origin = [description.x, description.y]
        @hp_stack = SpriteStack.new(viewport, *@origin)
        @stat_stack = SpriteStack.new(viewport, *@origin)
        @hp_bars = []
        create_hp_preview
        create_stat_preview
        @hp_stack.visible = @stat_stack.visible = false
      end

      # Show the preview matching the selected option and its current value
      # @param option_symbol [Symbol, nil] key of the selected option
      def refresh(option_symbol)
        state = [option_symbol, ColorblindPalettes.hp_bar_palette, ColorblindPalettes.stat_marker_palette]
        return if state == @last_state

        @last_state = state
        refresh_hp(option_symbol == :hp_bar_palette)
        refresh_stats(option_symbol == :stat_marker_palette)
      end

      private

      def create_hp_preview
        bar_width, bar_height = BattleUI::InfoBar::HP_BAR_INFO
        # Strip behind the bar, like the battle bar frame, so palettes are judged on the right background
        strip = card_texture(bar_width + HP_STRIP_MARGIN * 2, bar_height + HP_STRIP_MARGIN * 2, HP_STRIP_COLORS)
        HP_RATES.each_with_index do |rate, index|
          label = @hp_stack.add_text(10, hp_bar_y(index) - 6, 36, 16, "#{(rate * 100).round} %", 2, color: 33)
          label.draw_shadow = false
          @hp_stack.add_sprite(HP_BAR_POSITION[0] - HP_STRIP_MARGIN, hp_bar_y(index) - HP_STRIP_MARGIN, nil).bitmap = strip
        end
      end

      def create_stat_preview
        card_x, card_y, width, height = STAT_CARD_RECT
        @stat_stack.add_sprite(card_x, card_y, nil).bitmap = card_texture(width, height, STAT_CARD_COLORS)
        @markers = STAT_STAGES.each_index.map do |row|
          y = BattleInfoStats.row_y(STAT_MARKER_POSITION, row)
          @stat_stack.add_text(card_x + 4, y - 4, 70, 16, text_get(*BattleInfoStats::STAGE_ROWS[row][0]), color: 0)
          Array.new(BattleInfoStats::MARKER_COUNT) do |column|
            @stat_stack.add_sprite(STAT_MARKER_POSITION[0] + column * BattleInfoStats::MARKER_SPACING, y, nil)
          end
        end
      end

      # UI::Bar has no texture setter, so the preview bars are rebuilt when the palette changes
      # @param visible [Boolean]
      def refresh_hp(visible)
        @hp_stack.visible = visible
        @hp_bars.each(&:dispose)
        @hp_bars.clear
        return unless visible

        texture = ColorblindPalettes.hp_bar_texture
        HP_RATES.each_with_index do |rate, index|
          bar = UI::Bar.new(@viewport, @origin[0] + HP_BAR_POSITION[0], @origin[1] + hp_bar_y(index), texture,
                            *BattleUI::InfoBar::HP_BAR_INFO)
          bar.rate = rate
          @hp_bars << bar
        end
      end

      # @param visible [Boolean]
      def refresh_stats(visible)
        @stat_stack.visible = visible
        return unless visible

        STAT_STAGES.each_with_index do |stage, row|
          @markers[row].each_with_index do |marker, column|
            marker.bitmap = BattleInfoStats.marker_texture(BattleInfoStats.stage_marker_type(stage, column))
          end
        end
      end

      # @param index [Integer]
      # @return [Integer] y of a preview bar inside the description panel
      def hp_bar_y(index)
        return HP_BAR_POSITION[1] + index * HP_BAR_SPACING
      end

      # Plain rectangle with a 1px border
      # @param width [Integer]
      # @param height [Integer]
      # @param colors [Array<String>] border and fill colors ('RRGGBB')
      # @return [Texture]
      def card_texture(width, height, colors)
        border, fill = colors
        return ColorblindPalettes.cached_texture(:"preview_card_#{width}x#{height}_#{fill}") do
          ColorblindPalettes.build_texture(width, height) do |image|
            image.fill_rect(0, 0, width, height, ColorblindPalettes.color(border))
            image.fill_rect(1, 1, width - 2, height - 2, ColorblindPalettes.color(fill))
          end
        end
      end
    end
  end
end

module GamePlay
  class Options
    # Show the color-blind preview in the description panel
    module ColorblindPreviewHook
      def update_graphics
        super
        @colorblind_preview&.refresh(@order[@index])
      end

      private

      def create_description
        super
        @colorblind_preview = UI::Options::ColorblindPreview.new(@viewport, @description)
      end
    end

    prepend ColorblindPreviewHook
  end
end
