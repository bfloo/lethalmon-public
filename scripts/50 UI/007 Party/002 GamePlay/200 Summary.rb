module GamePlay
  # Scene displaying the Summary of a Pokemon
  class Summary < BaseCleanUpdate::FrameBalanced
    remove_const :LAST_STATE
    remove_const :KEYS
    remove_const :TEXT_INDEXES
    # @return [Integer] Last state index in this scene
    LAST_STATE = 4
    # Index of the learnable moves page
    MOVEPOOL_PAGE = 4
    # Array of Key to press
    KEYS = [
      %i[DOWN LEFT RIGHT B],
      %i[DOWN LEFT RIGHT B],
      %i[A LEFT RIGHT B],
      %i[A LEFT RIGHT B],
      %i[A LEFT RIGHT B],
      %i[A LEFT RIGHT B],
      %i[A LEFT RIGHT B],
      %i[A LEFT RIGHT B],
      %i[A LEFT RIGHT B],
      %i[A LEFT RIGHT B],
      %i[A LEFT RIGHT B]
    ]
    # Text base indexes in the file (◄ / ► are filled by refresh_page_labels)
    TEXT_INDEXES = [
      [112, nil, nil, 115], # 0 memo
      [112, nil, nil, 115], # 1 stats
      [117, nil, nil, 115], # 2 moves
      [118, nil, nil, 13],  # 3 moving a move
      [119, nil, nil, 13],  # 4 confirming the move
      [117, 113, 116, 115], # 5 moves, in skill choice mode
      [117, nil, nil, 115], # 6 evolutions
      [nil, nil, nil, 13],  # 7 evolutions, list opened
      [117, nil, nil, 115], # 8 learnable moves
      [nil, nil, nil, 13],  # 9 learnable moves, list scrolled
      [nil, nil, nil, 13]   # 10 learnable moves, choosing the category
    ]
    # Name of each page for the ◄ / ► buttons
    PAGE_LABELS = [116, 114, 113, :evolutions, :movepool].freeze
    # States where ◄ / ► change the page
    PAGE_NAVIGATION_STATES = [0, 1, 2, 6, 8].freeze
    # Button state of each step of the learnable moves page
    MOVEPOOL_STATES = { nil => 8, scroll: 9, category: 10 }.freeze

    # Module adding the Evolutions and the learnable moves pages to the scene
    module EvolutionPage
      private

      # Create the various UI
      def create_uis
        @uis = [
          UI::Summary_Memo.new(@viewport),
          UI::Summary_Stat.new(@viewport),
          UI::Summary_Skills.new(@viewport),
          UI::Summary_Evolution.new(@viewport),
          UI::Summary_Movepool.new(@viewport)
        ]
      end

      # Create the generic base
      def create_base
        @base_ui = UI::SummaryUI.new(@viewport, load_texts, KEYS, ctrl_id_state)
        init_win_text
      end

      # Load all the text for the scene
      # @return [Array<Array<String>>]
      def load_texts
        TEXT_INDEXES.collect do |text_indexes|
          text_indexes.collect { |text_id| resolve_ctrl_text(text_id) }
        end
      end

      # Get a button text
      # @param text_id [Integer, Symbol, nil]
      # @return [String, nil]
      def resolve_ctrl_text(text_id)
        return EvolutionDescriber.text(EvolutionDescriber::TITLE) if text_id == :evolutions
        return MovepoolDescriber.text(MovepoolDescriber::PAGE_LABEL) if text_id == :movepool

        return text_id && ext_text(9000, text_id)
      end

      # Tell if a UI page is available for the current creature
      # @param ui [SpriteStack]
      # @return [Boolean]
      def ui_available?(ui)
        return ui.available_for?(@pokemon) if ui.respond_to?(:available_for?)

        return super
      end

      # Retrieve the ID state of the ctrl button
      # @return [Integer] a number sent to @base_ui.mode to choose the texts to show
      def ctrl_id_state
        case @index
        when 0
          return 0
        when 1
          return 1
        when 2
          return 5 if @mode == :skill
          return 4 if @skill_index >= 0
          return 3 if @selecting_move

          return 2
        when 3
          return @selecting_evolution ? 7 : 6
        when MOVEPOOL_PAGE
          return MOVEPOOL_STATES[@movepool_step]
        end
      end

      # Update the control button state
      def update_ctrl_state
        hide_movepool_prompt
        @base_ui.mode = ctrl_id_state
        refresh_page_labels
        @uis[MOVEPOOL_PAGE].cursor_shown = @movepool_step == :category
        show_movepool_prompt
      end

      # Show the category prompt in the win text
      def show_movepool_prompt
        return unless @index == MOVEPOOL_PAGE && @movepool_step == :category

        @base_ui.show_win_text(MovepoolDescriber.text(MovepoolDescriber::CATEGORY_PROMPT))
      end

      # Hide the category prompt (must be called before @base_ui.mode=)
      def hide_movepool_prompt
        return if @mode == :skill
        return unless @base_ui.win_text_visible?

        @base_ui.hide_win_text
      end

      # Set the ◄ / ► button texts with the neighbour pages
      def refresh_page_labels
        return unless PAGE_NAVIGATION_STATES.include?(ctrl_id_state)

        texts = @base_ui.button_texts.dup
        texts[1] = resolve_ctrl_text(PAGE_LABELS[neighbour_page(-1)])
        texts[2] = resolve_ctrl_text(PAGE_LABELS[neighbour_page(1)])
        @base_ui.button_texts = texts
      end

      # Get the next available page in the given direction
      # @param direction [Integer] -1 or 1
      # @return [Integer]
      def neighbour_page(direction)
        page = @index
        (LAST_STATE + 1).times do
          page += direction
          page = 0 if page > LAST_STATE
          page = LAST_STATE if page < 0
          break if ui_available?(@uis[page])
        end
        return page
      end
    end

    prepend EvolutionPage
  end
end
