module GamePlay
  class ZoneViewer < BaseCleanUpdate::FrameBalanced
    MAX_VISIBLE = 8
    COLS = 4

    def initialize
      super()
      @encounters = $wild_battle.encounters_at_current_position.map(&:to_creature)
      @index = 0
    end

    def create_graphics
      create_viewport
      create_background
      create_scrollbar
      create_pokemon_list
      create_entries_box
      update_list
    end

    def update_inputs
      @running = false if Input.trigger?(:B)
      @running = false if Input.trigger?(:A)

      max_index = @encounters.size - 1
      return if max_index < 0

      if Input.trigger?(:DOWN)
        @index = (@index + COLS).clamp(0, max_scroll_index)
        update_list
        update_scrollbar
      elsif Input.trigger?(:UP)
        @index = (@index - COLS).clamp(0, max_scroll_index)
        update_list
        update_scrollbar
      elsif Mouse.wheel != 0
        @index = (@index - Mouse.wheel * COLS).clamp(0, max_scroll_index)
        Mouse.wheel = 0
        update_list
        update_scrollbar
      end
    end

    private

    def create_viewport
      @viewport = Viewport.create(:main, 50_000)
    end

    def create_scrollbar
      @stack = UI::SpriteStack.new(@viewport, default_cache: :pokedex)
      @scrollbar = @stack.add_sprite(309, 36, 'zoneviewer_scroll')
      @scrollbut = @stack.add_sprite(308, 41, 'but_scroll')
      update_scrollbar
    end


    def create_background
      @background = UI::SpriteStack.new(@viewport, 0, 0, default_cache: :pokedex)
      @background.add_background('zone_viewer')
    end

    def create_pokemon_list
      if @encounters.empty?
        @empty_text = UI::SpriteStack.new(@viewport)
        @empty_text.add_text(138, 170, 50, 50, ext_text(1, 32), 1, color: 9)
      else
        @entries = Array.new(MAX_VISIBLE) { |i| ::UI::ZoneViewerEntry.new(@viewport, i) }
      end
    end

    def create_entries_box
      @entries_box = UI::SpriteStack.new(@viewport, default_cache: :pokedex)
      @entries_box.add_sprite(0, 0, 'zone_viewer_boxes')
    end

    def base_index
      return 0 if @encounters.size <= MAX_VISIBLE
      row = @index / COLS
      max_row = ((@encounters.size - 1) / COLS) - (MAX_VISIBLE / COLS) + 1
      return row.clamp(0, max_row) * COLS
    end

    def max_scroll_index
      last_row = (@encounters.size - 1) / COLS
      visible_rows = MAX_VISIBLE / COLS
      return [last_row - visible_rows + 1, 0].max * COLS
    end

    def update_scrollbar
      total_rows = ((@encounters.size - 1) / COLS) + 1
      max_rows = MAX_VISIBLE / COLS
      @scrollbar.visible = @scrollbut.visible = total_rows > max_rows
      return unless total_rows > max_rows

      current_row = @index / COLS
      max_scroll_row = total_rows - max_rows
      @scrollbut.y = 41 + 150 * current_row / max_scroll_row
    end

    def update_list
      if @encounters.empty?
        @empty_text&.visible = true
        @entries&.each { |e| e.visible = false }
        @scrollbar.visible = @scrollbut.visible = false
        return
      end

      @empty_text&.visible = false
      base = base_index
      @entries.each_with_index do |entry, i|
        pos = base + i
        pokemon = @encounters[pos]
        if pokemon
          entry.data = pokemon
          entry.visible = true
        else
          entry.visible = false
        end
      end
    end
  end
end