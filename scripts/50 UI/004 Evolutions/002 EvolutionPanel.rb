module UI
  module Evolutions
    # UI part displaying the scrolling evolution list and its detail panel
    # @note shared by the Summary page and the Pokedex info page: a PFM::Pokemon source
    #   reveals the condition states, a species / form pair gives a neutral reading
    class Panel < SpriteStack
      # Number of rows shown at once
      VISIBLE_ROWS = 4
      # Width of the detail panel
      DETAIL_WIDTH = 296
      # Maximum number of conditions per evolution in the project data
      MAX_CHECKS = 2
      # Sheet of the state marks, square cells in the met / unmet / action order
      # @note the cell count is read from the image, an incomplete sheet stays usable
      MARKS_FILENAME = 'summary/evolution_marks'
      # Side of a sheet cell
      MARK_SIZE = 10
      # Drop of the image in the 16px line, to align it on the PokemonDS cap height
      MARK_OFFSET_Y = 3
      # Sheet cell by condition state
      MARK_COLUMNS = { met: 0, unmet: 1, action: 2 }.freeze
      # Relative abscissa of the second condition
      CHECK_COLUMN = 148
      # Width of a condition text when it shares the line
      NARROW_TEXT_WIDTH = CHECK_COLUMN - MARK_SIZE - 7

      # @return [Integer] index of the selected evolution
      attr_reader :index
      # @return [Array<EvolutionDescriber::Entry>]
      attr_reader :entries

      # Create a new evolution panel
      # @param viewport [Viewport]
      # @param list_x [Integer] top left corner of the list
      # @param list_y [Integer]
      # @param detail_x [Integer] top left corner of the detail panel
      # @param detail_y [Integer]
      # @param list_width [Integer] narrower in the Pokedex
      # @param detail_width [Integer]
      def initialize(viewport, list_x:, list_y:, detail_x:, detail_y:,
                     list_width: Row::WIDTH, detail_width: DETAIL_WIDTH)
        super(viewport, 0, 0, default_cache: :interface)
        @entries = []
        @index = 0
        @offset = 0
        @detail_width = detail_width
        @rows = Array.new(VISIBLE_ROWS) { |position| Row.new(viewport, list_x, list_y, position, list_width) }
        create_detail(detail_x, detail_y)
        create_empty_text(list_x, list_y, list_width)
        refresh_visibility
      end

      # Set the creature described
      # @param source [PFM::Pokemon, Array(Symbol, Integer), nil] a real creature, or a
      #   species / form pair for a neutral lookup
      def data=(source)
        @entries = build_entries(source)
        @index = 0
        @offset = 0
        refresh_rows
        refresh_detail
        refresh_visibility
      end

      # @param value [Integer] wanted index, brought back in bounds by cycling
      # @note the equality guard matters: the mouse hover assigns the index on every
      #   frame it moves, and a refresh rebuilds four icons and their animations
      def index=(value)
        return if @entries.empty?

        max_index = @entries.size - 1
        value = max_index if value < 0
        value = 0 if value > max_index
        return if value == @index

        @index = value
        adjust_offset
        refresh_rows
        refresh_detail
      end

      # Update the selection from the UP and DOWN keys
      # @return [Boolean] if the selection moved
      def update_index_inputs
        return false if @entries.size < 2

        delta = 0
        delta -= 1 if Input.repeat?(:UP)
        delta += 1 if Input.repeat?(:DOWN)
        return false if delta == 0

        self.index = @index + delta
        return true
      end

      # Update the icon animations of the shown rows
      def update
        @rows.each(&:update)
      end

      # Get the index of the evolution hovered by the mouse
      # @return [Integer, nil] nil outside the list
      def index_at_mouse
        position = @rows.index(&:mouse_in?)
        return nil unless position

        return @offset + position
      end

      # Change the visibility of the UI
      # @param value [Boolean]
      def visible=(value)
        @shown = value
        super
        refresh_visibility
      end

      # Dispose the rows, which are not part of this SpriteStack
      def dispose
        @rows.each(&:dispose)
        super
      end

      private

      # @param source [PFM::Pokemon, Array, nil]
      # @return [Array<EvolutionDescriber::Entry>]
      def build_entries(source)
        return [] unless source
        return EvolutionDescriber.entries_for(source.first, source.last.to_i) if source.is_a?(Array)

        return EvolutionDescriber.entries_for(source)
      end

      def create_detail(x, y)
        @sentence = create_text(x, y, @detail_width, 0, 32)
        @checks = Array.new(MAX_CHECKS) { |slot| create_check_slot(x + slot * CHECK_COLUMN, y + 34) }
        @status = create_text(x, y + 50, @detail_width - 54, 0, 33)
        @counter = create_text(x + @detail_width - 50, y + 50, 50, 2, 33)
      end

      # Create one condition slot: its state mark, then its numeric complement
      # @note the left gutter holds either the image or the fallback character, never
      #   both, so the main text does not move with what is available
      # @return [Hash]
      def create_check_slot(x, y)
        slot = {
          glyph: create_text(x, y, MARK_SIZE + 2, 0, 32),
          text: create_text(x + MARK_SIZE + 3, y, NARROW_TEXT_WIDTH, 0, 32)
        }
        slot[:mark] = create_mark_sprite(x, y + MARK_OFFSET_Y) if mark_columns_count.positive?
        return slot
      end

      # @return [SpriteSheet]
      def create_mark_sprite(x, y)
        sprite = add_sprite(x, y, MARKS_FILENAME, mark_columns_count, 1, type: SpriteSheet)
        sprite.visible = false
        return sprite
      end

      # Get the number of cells of the sheet, deduced from its size (cells are square)
      # @return [Integer] 0 when the sheet does not exist yet
      def mark_columns_count
        return @mark_columns_count if @mark_columns_count

        return @mark_columns_count = 0 unless RPG::Cache.interface_exist?(MARKS_FILENAME)

        texture = RPG::Cache.interface(MARKS_FILENAME)
        return @mark_columns_count = 0 if texture.nil? || texture.height.to_i.zero?

        return @mark_columns_count = [texture.width / texture.height, 1].max
      end

      def create_empty_text(x, y, width)
        @empty_text = create_text(x, y + 24, width, 1, 33)
        @empty_text.text = EvolutionDescriber.text(EvolutionDescriber::NO_EVOLUTION)
      end

      # @return [Text]
      def create_text(x, y, width, align, color)
        text = add_text(x, y, width, 16, nil.to_s, align, color: color)
        text.draw_shadow = false
        return text
      end

      # Keep the selected row inside the visible window
      def adjust_offset
        return @offset = 0 if @entries.size <= VISIBLE_ROWS

        @offset = @index - VISIBLE_ROWS + 1 if @index >= @offset + VISIBLE_ROWS
        @offset = @index if @index < @offset
        @offset = @offset.clamp(0, @entries.size - VISIBLE_ROWS)
      end

      def refresh_rows
        @rows.each_with_index do |row, position|
          entry_index = @offset + position
          row.data = @entries[entry_index]
          row.selected = entry_index == @index
        end
      end

      def refresh_detail
        entry = @entries[@index]
        return unless entry

        @sentence.multiline_text = entry.sentence
        refresh_checks(entry)
        @status.text = entry.status_line
        @counter.text = "#{@index + 1}/#{@entries.size}"
      end

      # Fill the condition slots, leaving out those without a numeric complement
      # @param entry [EvolutionDescriber::Entry]
      def refresh_checks(entry)
        shown = entry.checks.reject { |check| check.text.to_s.empty? }
        # A lone condition spans the whole band, two of them share the columns
        @checks.first[:text].width = shown.size > 1 ? NARROW_TEXT_WIDTH : @detail_width - MARK_SIZE - 7
        @checks.each_with_index { |slot, index| refresh_check_slot(slot, shown[index]) }
      end

      # @param slot [Hash]
      # @param check [EvolutionDescriber::Check, nil]
      def refresh_check_slot(slot, check)
        slot[:text].text = check ? check.text : ''
        column = check && MARK_COLUMNS[check.status]
        slot[:mark_used] = !!(slot[:mark] && column && column < mark_columns_count)
        slot[:glyph].text = slot[:mark_used] || check.nil? ? '' : mark_character(check.status)
        return unless slot[:mark]

        slot[:mark].sx = column if slot[:mark_used]
        slot[:mark].visible = slot[:mark_used] && @shown != false
      end

      # Get the fallback character for a state without a cell in the sheet
      # @param status [Symbol]
      # @return [String]
      def mark_character(status)
        text_id = EvolutionDescriber::MARK_TEXT_IDS[status]
        return text_id ? EvolutionDescriber.text(text_id) : ''
      end

      # Apply the real visibility: list and detail, or the no-evolution message, never both
      def refresh_visibility
        shown = @shown != false
        filled = !@entries.empty?
        @empty_text.visible = shown && !filled
        [@sentence, @status].each { |text| text.visible = shown && filled }
        @counter.visible = shown && filled && @entries.size > VISIBLE_ROWS
        @rows.each { |row| row.visible = shown && filled }
        refresh_checks_visibility(shown && filled)
      end

      # Light a condition slot only when it has content
      # @param shown [Boolean]
      def refresh_checks_visibility(shown)
        @checks.each do |slot|
          filled = !slot[:text].text.to_s.empty?
          slot[:text].visible = shown
          slot[:glyph].visible = shown && filled && !slot[:mark_used]
          slot[:mark]&.visible = shown && filled && slot[:mark_used]
        end
      end
    end
  end
end
