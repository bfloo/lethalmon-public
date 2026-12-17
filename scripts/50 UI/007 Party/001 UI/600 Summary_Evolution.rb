module UI
  # UI part displaying the Evolutions of the Pokemon in the Summary
  # @note the layout lives in UI::Evolutions::Panel, shared with the Pokedex info page
  class Summary_Evolution < SpriteStack
    # Top left corner of the list, the left column being taken by UI::Summary_Top
    LIST_X = 112
    LIST_Y = 19
    # Top left corner of the detail panel, in the bottom band used by the other pages
    DETAIL_X = 16
    DETAIL_Y = 138
    BACKGROUND = 'summary/evolutions'

    # Create a new Evolutions UI for the summary
    # @param viewport [Viewport]
    def initialize(viewport)
      super(viewport, 0, 0, default_cache: :interface)
      add_background(BACKGROUND)
      @panel = Evolutions::Panel.new(
        viewport, list_x: LIST_X, list_y: LIST_Y, detail_x: DETAIL_X, detail_y: DETAIL_Y
      )
    end

    # Define the pokemon shown by this UI
    # @note the panel is only rebuilt once the page is about to be seen: the scene
    #   feeds every page on each creature change, and a rebuild generates one display
    #   creature per branch
    # @param pokemon [PFM::Pokemon]
    def data=(pokemon)
      super
      @pending = pokemon
      apply_pending if @shown
    end

    # Change the visibility of the UI
    # @param value [Boolean]
    def visible=(value)
      @shown = value
      super
      @panel.visible = value
      apply_pending if value
    end

    # Tell if the page has something to show, used to skip it on non evolving creatures
    # @param pokemon [PFM::Pokemon, nil]
    # @return [Boolean]
    def available_for?(pokemon)
      return false if pokemon.nil? || pokemon.egg?

      return EvolutionDescriber.evolves?(pokemon)
    end

    # @return [Integer] number of listed evolutions
    def count
      return @panel.entries.size
    end

    # @param value [Integer]
    def index=(value)
      @panel.index = value
    end

    # @return [Boolean] if the selection moved
    def update_index_inputs
      return @panel.update_index_inputs
    end

    # @return [Integer, nil] index of the hovered evolution, nil outside the list
    def index_at_mouse
      return @panel.index_at_mouse
    end

    # Update the icon animations of the list
    def update
      @panel.update
    end

    def dispose
      @panel.dispose
      super
    end

    private

    # Push the stored creature into the panel when it is stale
    def apply_pending
      return unless @pending

      @panel.data = @pending
      @pending = nil
    end
  end
end
