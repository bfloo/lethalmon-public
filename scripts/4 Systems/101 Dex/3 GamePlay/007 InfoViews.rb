module GamePlay
  # Module handling the views of the Pokedex info page (info, evolutions, learnable moves)
  module InfoViews
    # List of views in display order
    VIEWS = %i[info evolutions movepool].freeze
    # Position of the evolution list
    LIST_X = 124
    LIST_Y = 35
    LIST_WIDTH = 186
    # Position of the evolution detail
    DETAIL_X = 11
    DETAIL_Y = 151
    DETAIL_WIDTH = 298
    # Position of the view name (font 0, the only one with the arrows)
    HINT_X = 3
    HINT_Y = 135
    HINT_WIDTH = 122
    # Index of the A button
    VIEW_BUTTON_INDEX = 0

    # Update the mouse
    # @param moved [Boolean]
    # @return [Boolean] false when an input was consumed
    def update_mouse(moved)
      return super unless @dex_view == :movepool
      return super unless @movepool_panel.update_mouse

      play_cursor_se
      return false
    end

    private

    # Create the creature page and the view panels
    def create_creature_page
      super
      @evolutions_panel = UI::Evolutions::Panel.new(
        @viewport,
        list_x: LIST_X, list_y: LIST_Y, detail_x: DETAIL_X, detail_y: DETAIL_Y,
        list_width: LIST_WIDTH, detail_width: DETAIL_WIDTH
      )
      @movepool_panel = UI::Movepool::DexPanel.new(@viewport)
      create_view_hint
      @dex_view = :info
      @evolutions_panel.visible = false
      @movepool_panel.visible = false
    end

    # Create the text showing the current view
    def create_view_hint
      @view_hint_stack = UI::SpriteStack.new(@viewport)
      @view_hint = @view_hint_stack.add_text(HINT_X, HINT_Y, HINT_WIDTH, 16, nil.to_s, 1, color: 33)
      @view_hint.draw_shadow = false
      @view_hint.visible = false
    end

    # Tell if the views can be shown in this state
    # @return [Boolean]
    def views_context?
      return true
    end

    # Tell if the views are available (caught creature)
    # @return [Boolean]
    def views_available?
      return false unless views_context?

      return @presenter ? @presenter.caught?(@pokemon) : false
    end

    # Show the next or the previous view
    # @param direction [Integer] -1 or 1
    def step_view(direction)
      return play_buzzer_se unless views_available?

      play_decision_se
      @dex_view = VIEWS[(VIEWS.index(@dex_view) + direction) % VIEWS.size]
      apply_view_visibility
    end

    # Update the visibility of the views
    def apply_view_visibility
      available = views_available?
      @dex_view = :info unless available
      apply_pending_evolutions if @dex_view == :evolutions
      apply_pending_movepool if @dex_view == :movepool
      @evolutions_panel.visible = @dex_view == :evolutions
      @movepool_panel.visible = @dex_view == :movepool
      @creature_page.details_visible = @dex_view == :info if available
      refresh_view_hint(available)
      refresh_view_button
    end

    # Update the text showing the current view
    # @param available [Boolean]
    def refresh_view_hint(available)
      return unless @view_hint

      @view_hint.visible = available
      return unless available

      @view_hint.text = view_name(@dex_view)
    end

    # Get the name of a view
    # @param view [Symbol]
    # @return [String]
    def view_name(view)
      case view
      when :evolutions then EvolutionDescriber.text(EvolutionDescriber::HINT_EVOLUTIONS)
      when :movepool then MovepoolDescriber.text(MovepoolDescriber::HINT_MOVEPOOL)
      else EvolutionDescriber.text(EvolutionDescriber::HINT_INFO)
      end
    end

    # Update the text of the A button
    def refresh_view_button
      return idle_view_button unless @dex_view == :movepool

      set_view_button_text(MovepoolDescriber.text(MovepoolDescriber::CATEGORY_BUTTON))
    end

    # Update the text of the A button outside the learnable moves view
    def idle_view_button; end

    # Set the text of the A button
    # @param text [String, nil]
    def set_view_button_text(text)
      texts = @base_ui.button_texts.dup
      texts[VIEW_BUTTON_INDEX] = text
      @base_ui.button_texts = texts
    end

    # Mark the panels as outdated (they are rebuilt when shown)
    def refresh_views
      @evolutions_dirty = true
      @movepool_dirty = true
      apply_pending_evolutions if @dex_view == :evolutions
      apply_pending_movepool if @dex_view == :movepool
    end

    # Rebuild the evolution list if outdated
    def apply_pending_evolutions
      return unless @evolutions_dirty && @evolutions_panel && @pokemon

      @evolutions_dirty = false
      @evolutions_panel.data = [@pokemon.db_symbol, @pokemon.form]
    end

    # Rebuild the move lists if outdated
    def apply_pending_movepool
      return unless @movepool_dirty && @movepool_panel && @pokemon

      @movepool_dirty = false
      @movepool_panel.describe(@pokemon.db_symbol, @pokemon.form)
    end

    # Show the next category of the learnable moves
    def next_movepool_category
      play_cursor_se
      @movepool_panel.step_category(1)
    end

    # Update the view inputs
    # @return [Boolean] if the input was consumed
    def update_view_navigation
      return false unless @evolutions_panel

      if Input.trigger?(:LEFT) || Input.trigger?(:RIGHT)
        step_view(Input.trigger?(:LEFT) ? -1 : 1)
        return true
      end
      return update_movepool_scroll if @dex_view == :movepool
      return false unless @dex_view == :evolutions
      return false unless @evolutions_panel.update_index_inputs

      play_cursor_se
      return true
    end

    # Scroll the learnable moves (UP / DOWN never change the creature on this view)
    # @return [Boolean] if the input was consumed
    def update_movepool_scroll
      delta = UI::Movepool.vertical_input
      return false if delta == 0

      play_cursor_se if @movepool_panel.scroll(delta)
      return true
    end
  end

  class Dex
    # Module adding the views to the Pokedex
    module DexViews
      include InfoViews

      private

      # Tell if the views can be shown in this state
      # @return [Boolean]
      def views_context?
        return info_state?
      end

      # Change the state of the Interface
      # @param state [Integer] the id of the state
      def change_state(state)
        @dex_view = :info
        super
        apply_view_visibility
      end

      # Update the description panel
      def update_description
        super
        refresh_views
      end

      # Update the navigation in the description state
      # @return [Boolean] false when an input was consumed
      def update_descr_navigation
        return false if update_view_navigation

        return super
      end

      # Action triggered when A is pressed
      def action_a
        return next_movepool_category if @dex_view == :movepool

        super
      end

      # Update the text of the A button outside the learnable moves view
      def idle_view_button
        refresh_shiny_button
      end
    end

    prepend DexViews
  end

  class DexInfo
    # Module adding the views to the single-creature page
    module DexInfoViews
      include InfoViews

      private

      # Render the creature
      def refresh
        super
        refresh_views
        apply_view_visibility
      end

      # Update the UI inputs
      # @return [Boolean] false when an input was consumed
      def update_inputs
        return false if update_view_navigation

        return super
      end

      # Action triggered when A is pressed
      def action_a
        return next_movepool_category if @dex_view == :movepool

        step_view(1)
      end

      # Update the text of the A button outside the learnable moves view
      def idle_view_button
        label = case @dex_view
                when :info then EvolutionDescriber.text(EvolutionDescriber::TITLE)
                when :evolutions then MovepoolDescriber.text(MovepoolDescriber::VIEW_TITLE)
                end
        set_view_button_text(label)
      end
    end

    prepend DexInfoViews
  end
end
