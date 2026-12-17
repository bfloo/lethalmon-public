module UI
  module IVManager
    # Master UI composition managing all IV editor sub-components
    class Composition < SpriteStack
      # Screen width used for centering calculations
      SCREEN_WIDTH = 320
      # Color for the total IV value text
      TOTAL_COLOR = [0, 212, 255]
      TOTAL_OUTLINE_COLOR = [0, 70, 85]
      # Color for the cost value text (gold when affordable, red when not)
      COST_COLOR = [255, 204, 0]
      COST_OUTLINE_COLOR = [85, 68, 0]
      COST_ERROR_COLOR = [255, 68, 68]
      COST_ERROR_OUTLINE_COLOR = [85, 23, 23]

      # @return [Integer] current stat index (0-5)
      attr_reader :stat_index
      # @return [Integer] current party index
      attr_reader :party_index
      # @return [Symbol] current cursor mode (:party or :stat)
      attr_reader :cursor_mode
      # @return [Integer] party size
      attr_reader :party_size

      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport, 0, 0, default_cache: :interface)
        @party = $actors
        @party_size = @party.size
        @stat_index = 0
        @party_index = 0
        @cursor_mode = :stat
        @iv_data = IVWorkingData.new(@party)
        create_all_graphics
        select_stat(0)
        refresh_stat_values
      end

      # Update each frame (GIF animation + icon animation)
      def update
        @pokemon_panel.update
        @party_row.update
      end

      # Compatibility with automatic_input_update
      # @return [Boolean]
      def done?
        return true
      end

      # Find which stat row the mouse is hovering
      # @return [Integer, nil]
      def find_hovered_stat_index
        @stat_rows.each_with_index do |row, index|
          return index if row.hovered?
        end

        return nil
      end

      # Find which party slot the mouse is hovering
      # @return [Integer, nil]
      def find_hovered_party_index
        return @party_row.find_hovered_index
      end

      # Compute an IV value from the mouse position on the selected stat's bar
      # @return [Integer, nil]
      def bar_mouse_iv
        return @stat_rows[@stat_index].iv_from_mouse_position
      end

      # Set the selected stat's IV to a specific value (with constraints)
      # @param value [Integer] the target IV value
      # @return [Boolean] true if the value changed
      def assign_iv(value)
        return false unless @iv_data.assign_iv(@stat_index, value)

        refresh_stat_values
        return true
      end

      # Increase the selected stat's IV by step
      # @param step [Integer] amount to increase
      # @return [Boolean] true if the value changed
      def increase_iv(step)
        return assign_iv(@iv_data.iv_for(@stat_index) + step)
      end

      # Decrease the selected stat's IV by step
      # @param step [Integer] amount to decrease
      # @return [Boolean] true if the value changed
      def decrease_iv(step)
        return assign_iv(@iv_data.iv_for(@stat_index) - step)
      end

      # Set the selected stat's IV to maximum (31)
      # @return [Boolean] true if the value changed
      def maximize_iv
        return assign_iv(IV_MAX)
      end

      # Reset the selected stat's IV to zero
      # @return [Boolean] true if the value changed
      def reset_iv
        return assign_iv(0)
      end

      # Switch cursor between party row and stat rows
      # @param mode [Symbol] :party or :stat
      def select_mode(mode)
        @cursor_mode = mode
        if mode == :party
          STAT_COUNT.times { |i| @stat_rows[i].selected = false }
          @party_row.active = true
        else
          @party_row.active = false
          select_stat(@stat_index)
        end
      end

      # Select a stat row by index
      # @param index [Integer] stat index 0-5
      def select_stat(index)
        @stat_index = index.clamp(0, STAT_COUNT - 1)
        @cursor_mode = :stat
        @party_row.active = false
        STAT_COUNT.times do |i|
          @stat_rows[i].selected = (i == @stat_index)
        end
      end

      # Switch to a different party Pokemon
      # @param index [Integer] party index (wraps around)
      def select_pokemon(index)
        return if @party.empty?

        @party_index = index % @party_size
        @iv_data.select(@party_index)
        @pokemon_panel.pokemon = @party[@party_index]
        @party_row.refresh(@party, @party_index)
        refresh_stat_values
      end

      # Delegate to IVWorkingData
      # @return [Boolean]
      def modified?
        return @iv_data.modified?
      end

      # Delegate to IVWorkingData
      def apply_all_changes
        @iv_data.apply_all
      end

      # Total cost to apply all IV changes
      # @return [Integer]
      def total_cost
        return @iv_data.total_cost
      end

      # Whether the player can afford the current changes
      # @return [Boolean]
      def affordable?
        return total_cost <= PFM.game_state.money
      end

      private

      def create_all_graphics
        create_header
        create_party_row
        create_pokemon_panel
        create_stat_rows
        create_total_bar
        create_cost_bar
      end

      def create_header
        @header = add_sprite(0, HEADER_Y, 'ev_manager/header')
        @header_text = add_text(0, 0, SCREEN_WIDTH, 14, ext_text(TEXT_FILE_ID, 19), 1, nil, color: 10)
      end

      def create_party_row
        @party_row = PartyRow.new(@viewport, PARTY_ROW_Y)
        push_sprite(@party_row)
        @party_row.refresh(@party, @party_index)
      end

      def create_pokemon_panel
        @pokemon_panel = PokemonPanel.new(@viewport, POKEMON_PANEL_X, POKEMON_PANEL_Y)
        push_sprite(@pokemon_panel)
        @pokemon_panel.pokemon = @party[@party_index]
      end

      def create_stat_rows
        @stat_rows = []
        STAT_COUNT.times do |index|
          row_y = STAT_ROWS_Y + index * STAT_ROW_PITCH
          row = StatRow.new(@viewport, STAT_ROWS_X, row_y, index)
          @stat_rows << row
          push_sprite(row)
        end
      end

      def create_total_bar
        @total_background = add_sprite(TOTAL_BOX_X, TOTAL_BOX_Y, 'ev_manager/total_bar')
        @total_label = add_text(TOTAL_BOX_X + 6, TOTAL_BOX_Y + 1, 30, 16, ext_text(TEXT_FILE_ID, 20), 0, nil, color: 10)
        @total_value = add_text(TOTAL_BOX_X + 6, TOTAL_BOX_Y + 1, 76, 16, '', 2, nil, color: 10)
        @total_value.fill_color = Color.new(*TOTAL_COLOR)
        @total_value.outline_color = Color.new(*TOTAL_OUTLINE_COLOR)
      end

      def create_cost_bar
        cost_x = TOTAL_BOX_X + 92
        @cost_background = add_sprite(cost_x, TOTAL_BOX_Y, 'ev_manager/total_bar')
        @cost_label = add_text(cost_x + 6, TOTAL_BOX_Y + 1, 30, 16, ext_text(TEXT_FILE_ID, 10), 0, nil, color: 10)
        @cost_value = add_text(cost_x + 6, TOTAL_BOX_Y + 1, 76, 16, '', 2)
        @cost_value.fill_color = Color.new(*COST_COLOR)
        @cost_value.outline_color = Color.new(*COST_OUTLINE_COLOR)
      end

      def refresh_stat_values
        STAT_COUNT.times do |index|
          @stat_rows[index].update_value(@iv_data.iv_for(index))
        end
        # Total: sum of all 6 IVs, no cap (max theoretical = 6 * 31 = 186)
        @total_value.text = @iv_data.working_total.to_s
        refresh_cost_display
      end

      def refresh_cost_display
        cost = total_cost
        @cost_value.text = "#{cost} $"
        if affordable?
          @cost_value.fill_color = Color.new(*COST_COLOR)
          @cost_value.outline_color = Color.new(*COST_OUTLINE_COLOR)
        else
          @cost_value.fill_color = Color.new(*COST_ERROR_COLOR)
          @cost_value.outline_color = Color.new(*COST_ERROR_OUTLINE_COLOR)
        end
      end
    end
  end
end