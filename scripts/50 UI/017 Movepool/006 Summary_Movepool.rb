module UI
  # UI part displaying the learnable moves in the Summary
  # @note stored here and not in 007 Party, which is loaded before Movepool::BrowserHolder
  class Summary_Movepool < SpriteStack
    include Movepool::BrowserHolder

    # Name of the background
    BACKGROUND = 'summary/movepool'
    # Layout of the move list
    LIST_LAYOUT = {
      x: 112, y: 19, columns: 1, rows: 11, column_step: 0, row_step: 16, cell_width: 182,
      empty: [108, 99, 200], arrow_x: 297, arrow_up_y: 22, arrow_down_y: 184
    }.freeze
    # Layout of the category list
    CATEGORY_LAYOUT = { x: 14, rows_y: [128, 143, 158, 173, 188], width: 86 }.freeze

    # Create a new Summary_Movepool UI
    # @param viewport [Viewport]
    def initialize(viewport)
      super(viewport, 0, 0, default_cache: :interface)
      add_background(BACKGROUND)
      @browser = Movepool::Browser.new(viewport, list_layout: LIST_LAYOUT, category_layout: CATEGORY_LAYOUT)
    end

    # Set the Pokemon shown (the lists are built when the page is shown)
    # @param pokemon [PFM::Pokemon]
    def data=(pokemon)
      super
      @pending = pokemon
      apply_pending if @shown
    end

    # Set the visibility of the UI
    # @param value [Boolean]
    def visible=(value)
      @shown = value
      super
      @browser.visible = value
      apply_pending if value
    end

    # Tell if the page is available for the Pokemon
    # @param pokemon [PFM::Pokemon, nil]
    # @return [Boolean]
    def available_for?(pokemon)
      return !pokemon.nil? && !pokemon.egg?
    end

    # Dispose the UI
    def dispose
      @browser.dispose
      super
    end

    private

    # Build the lists of the Pokemon waiting to be shown
    def apply_pending
      return unless @pending

      @browser.describe(@pending.db_symbol, @pending.form)
      @pending = nil
    end
  end
end
