module UI
  module Movepool
    # UI part displaying the learnable moves in the Pokedex
    class DexPanel < SpriteStack
      include BrowserHolder

      # Position of the frame
      FRAME_X = 131
      FRAME_Y = 35
      # Name of the frame
      FRAME = 'wininfos_moves'
      # Layout of the move list
      LIST_LAYOUT = {
        x: 11, y: 151, columns: 2, rows: 4, column_step: 149, row_step: 16, cell_width: 140,
        empty: [11, 167, 298], arrow_x: 303, arrow_up_y: 154, arrow_down_y: 203
      }.freeze
      # Layout of the category list
      CATEGORY_LAYOUT = { x: 140, rows_y: [40, 62, 82, 102, 122], width: 168 }.freeze

      # Create a new DexPanel
      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport, FRAME_X, FRAME_Y, default_cache: :pokedex)
        add_background(FRAME)
        @browser = Browser.new(viewport, list_layout: LIST_LAYOUT, category_layout: CATEGORY_LAYOUT)
      end

      # Set the visibility of the UI
      # @param value [Boolean]
      def visible=(value)
        super
        @browser.visible = value
      end

      # Dispose the UI
      def dispose
        @browser.dispose
        super
      end
    end
  end
end
