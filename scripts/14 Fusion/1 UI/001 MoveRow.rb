module UI
  module Fusion
    # Single clickable row showing one of a parent's moves, selectable as an inherited move
    class MoveRow < SpriteStack
      # RGB fill/outline colors used when the move can't be learned by the fused species
      COLOR_DISABLED = [[120, 120, 120], [40, 40, 40]]

      # @return [Symbol, nil] db_symbol of the move shown by this row
      attr_reader :move

      # @param viewport [Viewport]
      # @param x [Integer]
      # @param y [Integer]
      def initialize(viewport, x, y)
        super(viewport, x, y, default_cache: :interface)
        @move = nil
        @selected = false
        @learnable = false
        create_row_graphics
      end

      # Set the move shown by this row
      # @param skill [PFM::Skill, nil]
      def skill=(skill)
        @move = skill&.db_symbol
        @text.text = skill ? skill.name : ''
        @selected = false
        self.learnable = false
      end

      # @param value [Boolean] whether the underlying species can learn this move
      def learnable=(value)
        @learnable = value
        refresh_color
      end

      # @param value [Boolean]
      def selected=(value)
        @selected = value
        refresh_color
      end

      # @return [Boolean]
      def selected?
        return @selected
      end

      # @return [Boolean]
      def learnable?
        return @learnable
      end

      # @return [Boolean]
      def hovered?
        return @move && @text.simple_mouse_in?
      end

      private

      def create_row_graphics
        @text = add_text(CURSOR_INDENT, 0, PANEL_WIDTH - CURSOR_INDENT, 12, '', 0, nil, color: DEFAULT_COLOR)
        @text.draw_shadow = false
        refresh_color
      end

      def refresh_color
        unless @learnable
          fill_rgb, outline_rgb = COLOR_DISABLED
          @text.fill_color = Color.new(*fill_rgb)
          @text.outline_color = Color.new(*outline_rgb)
          return
        end

        @text.load_color(@selected ? INHERITED_COLOR : DEFAULT_COLOR)
      end
    end
  end
end
