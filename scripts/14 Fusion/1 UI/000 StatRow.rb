module UI
  module Fusion
    # Single text row showing one stat's IV or EV value
    class StatRow < SpriteStack
      # @param viewport [Viewport]
      # @param x [Integer]
      # @param y [Integer]
      # @param stat_index [Integer] index 0-5 in STAT_KEYS
      def initialize(viewport, x, y, stat_index)
        super(viewport, x, y, default_cache: :interface)
        @stat_index = stat_index
        @inherited = false
        create_row_graphics
      end

      # Refresh the displayed value
      # @param pokemon [PFM::Pokemon, nil]
      # @param mode [Symbol] :iv or :ev
      def refresh(pokemon, mode)
        unless pokemon
          @value_text.text = ''
          return
        end

        stat_key = STAT_KEYS[@stat_index]
        @value_text.text = pokemon.send(:"#{mode}_#{stat_key}").to_s
      end

      # @param value [Boolean] whether this value will be passed on to the fused Pokemon
      def inherited=(value)
        @inherited = value
        refresh_color
      end

      private

      def create_row_graphics
        @label_text = add_text(0, 0, PANEL_WIDTH - 30, 12, Fusion.stat_labels[@stat_index], 0, nil, color: DEFAULT_COLOR)
        @label_text.draw_shadow = false
        @value_text = add_text(PANEL_WIDTH - 30, 0, 30, 12, '', 2, nil, color: DEFAULT_COLOR)
        @value_text.draw_shadow = false
        refresh_color
      end

      def refresh_color
        @value_text.load_color(@inherited ? INHERITED_COLOR : DEFAULT_COLOR)
      end
    end
  end
end
