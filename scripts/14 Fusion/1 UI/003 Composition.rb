module UI
  module Fusion
    # Master UI composition: the two parent slots, move selection state, fusion gating
    # and the single navigation cursor used by keyboard/gamepad players
    class Composition < SpriteStack
      # ext_text index (in Data/Text/Dialogs/82.csv) of the status text shown per fusion_status value
      STATUS_TEXT_INDEXES = {
        missing_pokemon: 12,
        incompatible: 13,
        no_moves: 14,
        ready: 15
      }.freeze

      # @return [Symbol] :iv or :ev
      attr_reader :stat_mode
      # @return [Integer, nil] party index of the Pokemon kept
      attr_reader :keep_index
      # @return [Integer, nil] party index of the Pokemon merged (sacrificed)
      attr_reader :merge_index

      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport, 0, 0, default_cache: :interface)
        @stat_mode = :iv
        @keep_index = nil
        @merge_index = nil
        @focus_zone = :actions
        @focus_action_index = 0
        @focus_move_column = 0
        @focus_move_row = 0
        create_all_graphics
        refresh_status_text
        refresh_inheritance
        refresh_cursor_position
      end

      # Update animations each frame
      def update
        @keep_panel.update
        @merge_panel.update
      end

      # Compatibility with automatic_input_update
      # @return [Boolean]
      def done?
        return true
      end

      # @return [PFM::Pokemon, nil]
      def keep_pokemon
        return @keep_panel.pokemon
      end

      # @return [PFM::Pokemon, nil]
      def merge_pokemon
        return @merge_panel.pokemon
      end

      # @return [Symbol, nil] :keep, :merge, or nil if both slots are already filled
      def next_empty_slot
        return :keep unless keep_pokemon
        return :merge unless merge_pokemon

        return nil
      end

      # Assign a Pokemon to the next empty slot
      # @param index [Integer] party index of the chosen Pokemon
      # @return [Boolean] whether the assignment succeeded
      def assign_next(index)
        slot = next_empty_slot
        return false unless slot
        return false if index == @keep_index || index == @merge_index

        pokemon = $actors[index]
        if slot == :keep
          @keep_index = index
          @keep_panel.pokemon = pokemon
          $game_variables[Yuki::Var::Fusion_Keep] = index
        else
          @merge_index = index
          @merge_panel.pokemon = pokemon
          $game_variables[Yuki::Var::Fusion_Merge] = index
        end

        refresh_learnability
        refresh_status_text
        refresh_inheritance
        sanitize_focus!
        refresh_cursor_position
        return true
      end

      # Remove the last filled slot (merge in priority, then keep)
      # @return [Boolean] whether a slot was cleared
      def remove_last!
        if @merge_index
          @merge_index = nil
          @merge_panel.pokemon = nil
          $game_variables[Yuki::Var::Fusion_Merge] = 0
        elsif @keep_index
          @keep_index = nil
          @keep_panel.pokemon = nil
          $game_variables[Yuki::Var::Fusion_Keep] = 0
        else
          return false
        end

        refresh_learnability
        refresh_status_text
        refresh_inheritance
        sanitize_focus!
        refresh_cursor_position
        return true
      end

      # Toggle the IV/EV display on both panels
      def toggle_stat_mode!
        @stat_mode = @stat_mode == :iv ? :ev : :iv
        @keep_panel.stat_mode = @stat_mode
        @merge_panel.stat_mode = @stat_mode
        refresh_toggle_text
        refresh_inheritance
      end

      # @return [Array<Symbol>] every move currently checked, from both panels
      def chosen_moves
        return @keep_panel.selected_moves + @merge_panel.selected_moves
      end

      # Toggle the move row currently under the cursor, respecting the MAX_MOVES cap
      # @return [Boolean] whether the row's state changed
      def toggle_focused_move
        row = focused_move_row
        return false unless row
        return false unless row.learnable?

        if row.selected?
          row.selected = false
        else
          return false if chosen_moves.size >= MAX_MOVES

          row.selected = true
        end

        refresh_status_text
        sanitize_focus!
        refresh_cursor_position
        return true
      end

      # @return [Symbol] :missing_pokemon, :incompatible, :no_moves or :ready
      def fusion_status
        return :missing_pokemon unless keep_pokemon && merge_pokemon
        return :incompatible unless $pokemon_party.daycare.is_fusion_possible?
        return :no_moves if chosen_moves.empty?

        return :ready
      end

      # @return [Boolean] whether both slots are filled, compatible, and at least one move is chosen
      def fusion_ready?
        return fusion_status == :ready
      end

      # @return [String] the reason the fusion can't be performed right now, meant for a message box
      def fusion_blocker_message
        return status_message(fusion_status)
      end

      # Perform the fusion: create the fused Pokemon, add it to the party and withdraw both parents
      # @return [PFM::Pokemon, nil] the fused Pokemon, or nil if the fusion wasn't ready
      def perform_fusion!
        return nil unless fusion_ready?

        fused = $pokemon_party.daycare.fusion_with_chosen_moves(keep_pokemon, merge_pokemon, chosen_moves)
        withdraw_parents
        $pokemon_party.add_pokemon(fused)
        fused.item_holding = 0
        return fused
      end

      # --- Navigation cursor ---

      # @return [Symbol] what the currently focused item represents: :select, :remove, :fuse, :toggle or :move
      def focus_kind
        case @focus_zone
        when :actions then return ACTION_KINDS[@focus_action_index]
        when :toggle then return :toggle
        when :fuse then return :fuse
        else return :move
        end
      end

      # Move the navigation cursor
      # @param direction [Symbol] :up, :down, :left or :right
      def move_cursor(direction)
        case @focus_zone
        when :actions then move_cursor_in_actions(direction)
        when :toggle then move_cursor_in_toggle(direction)
        when :moves then move_cursor_in_moves(direction)
        when :fuse then move_cursor_in_fuse(direction)
        end
        refresh_cursor_position
      end

      # Move the cursor to whatever the mouse is currently hovering
      # @return [Boolean] whether the mouse hovers a focusable item
      def sync_focus_to_mouse
        index = @action_texts.find_index { |text| text.simple_mouse_in? }
        if index
          @focus_zone = :actions
          @focus_action_index = index
          refresh_cursor_position
          return true
        end

        if @stat_toggle_text.simple_mouse_in?
          @focus_zone = :toggle
          refresh_cursor_position
          return true
        end

        row_index = @keep_panel.move_rows.find_index(&:hovered?)
        if row_index
          @focus_zone = :moves
          @focus_move_column = 0
          @focus_move_row = row_index
          refresh_cursor_position
          return true
        end

        row_index = @merge_panel.move_rows.find_index(&:hovered?)
        if row_index
          @focus_zone = :moves
          @focus_move_column = 1
          @focus_move_row = row_index
          refresh_cursor_position
          return true
        end

        if fusion_ready? && @status_text.simple_mouse_in?
          @focus_zone = :fuse
          refresh_cursor_position
          return true
        end

        return false
      end

      private

      # @return [MoveRow, nil] the move row currently under the cursor, if any
      def focused_move_row
        return nil unless @focus_zone == :moves

        panel = @focus_move_column.zero? ? @keep_panel : @merge_panel
        return panel.move_rows[@focus_move_row]
      end

      def move_cursor_in_actions(direction)
        case direction
        when :left then @focus_action_index = (@focus_action_index - 1) % ACTION_KINDS.size
        when :right then @focus_action_index = (@focus_action_index + 1) % ACTION_KINDS.size
        when :down
          @focus_zone = :toggle
        end
      end

      def move_cursor_in_toggle(direction)
        case direction
        when :up then @focus_zone = :actions
        when :down
          return unless moves_zone_available?

          @focus_zone = :moves
          @focus_move_column = preferred_move_column
          @focus_move_row = 0
        end
      end

      def move_cursor_in_moves(direction)
        case direction
        when :left, :right
          other = 1 - @focus_move_column
          @focus_move_column = other if column_has_pokemon?(other)
        when :up
          if @focus_move_row <= 0
            @focus_zone = :toggle
          else
            @focus_move_row -= 1
          end
        when :down
          if @focus_move_row >= MAX_MOVES - 1
            @focus_zone = :fuse if fusion_ready?
          else
            @focus_move_row += 1
          end
        end
      end

      def move_cursor_in_fuse(direction)
        case direction
        when :up
          @focus_zone = :moves
          @focus_move_column = preferred_move_column
          @focus_move_row = MAX_MOVES - 1
        end
      end

      # @return [Boolean] whether at least one column has a Pokemon (so the moves zone is reachable)
      def moves_zone_available?
        return keep_pokemon || merge_pokemon ? true : false
      end

      # @param column [Integer] 0 = keep, 1 = merge
      # @return [Boolean]
      def column_has_pokemon?(column)
        return column.zero? ? !keep_pokemon.nil? : !merge_pokemon.nil?
      end

      # @return [Integer] the first column (0 = keep, 1 = merge) that has a Pokemon
      def preferred_move_column
        return keep_pokemon ? 0 : 1
      end

      # Make sure the cursor isn't left pointing at an empty column, or at the fuse
      # button, after a slot/move selection changes
      def sanitize_focus!
        if @focus_zone == :fuse && !fusion_ready?
          @focus_zone = :moves
          @focus_move_column = preferred_move_column if moves_zone_available?
          @focus_move_row = MAX_MOVES - 1
        end

        return unless @focus_zone == :moves
        return if column_has_pokemon?(@focus_move_column)

        if moves_zone_available?
          @focus_move_column = preferred_move_column
        else
          @focus_zone = :toggle
        end
      end

      # Reposition the cursor arrow next to the currently focused item
      def refresh_cursor_position
        apply_status_color
        x, y = cursor_target_position
        @cursor_sprite.x = x
        @cursor_sprite.y = y
      end

      def cursor_target_position
        case @focus_zone
        when :actions
          text = @action_texts[@focus_action_index]
          return [cursor_x_for_text(text), text.y]
        when :toggle
          return [cursor_x_for_text(@stat_toggle_text), @stat_toggle_text.y]
        when :moves
          row = focused_move_row
          return [row.x, row.y]
        when :fuse
          return [cursor_x_for_text(@status_text), @status_text.y]
        end
      end

      # @param text [Text] a left-aligned (already indented by CURSOR_INDENT) or centered Text
      # @return [Integer] x position just left of the text's actual rendered content
      def cursor_x_for_text(text)
        visual_left = text.align == 1 ? text.x + (text.width - text.real_width) / 2 : text.x
        return visual_left - CURSOR_INDENT
      end

      # Remove both parents from the party, accounting for the index shift caused by the first removal
      def withdraw_parents
        if @merge_index >= @keep_index
          $actors.delete_at(@keep_index)
          $actors.delete_at(@merge_index - 1)
        else
          $actors.delete_at(@keep_index)
          $actors.delete_at(@merge_index)
        end
      end

      def create_all_graphics
        create_action_row
        @keep_panel = SlotPanel.new(@viewport, LEFT_PANEL_X, PANEL_Y, ext_text(TEXT_FILE_ID, 8), true)
        push_sprite(@keep_panel)

        @merge_panel = SlotPanel.new(@viewport, RIGHT_PANEL_X, PANEL_Y, ext_text(TEXT_FILE_ID, 9), false)
        push_sprite(@merge_panel)

        @status_text = add_text(0, STATUS_TEXT_Y, SCREEN_WIDTH, 14, '', 1, nil, color: DEFAULT_COLOR)
        @status_text.draw_shadow = false

        @stat_toggle_text = add_text(0, TOGGLE_TEXT_Y, SCREEN_WIDTH, 12, '', 1, nil, color: DEFAULT_COLOR)
        @stat_toggle_text.load_color(INHERITED_COLOR)
        refresh_toggle_text

        @cursor_sprite = add_sprite(0, 0, 'arrow')
      end

      def create_action_row
        @action_texts = Fusion.action_labels.each_with_index.map do |label, index|
          text = add_text(ACTION_ITEM_XS[index] + CURSOR_INDENT, ACTION_ROW_Y, ACTION_ITEM_WIDTH - CURSOR_INDENT, 12, label, 0, nil, color: DEFAULT_COLOR)
          text.load_color(INHERITED_COLOR)
          text
        end
      end

      def refresh_toggle_text
        @stat_toggle_text.text = @stat_mode == :iv ? ext_text(TEXT_FILE_ID, 10) : ext_text(TEXT_FILE_ID, 11)
      end

      def refresh_learnability
        keep = keep_pokemon
        unless keep
          @keep_panel.refresh_move_learnability([])
          @merge_panel.refresh_move_learnability([])
          return
        end

        learnable = keep.data.move_set.map(&:move)
        # Randomized moves are outside the learnset of the species: every move of the parents can be inherited
        if PFM::Daycare.fusion_moves_unrestricted?
          learnable = [keep, merge_pokemon].compact.flat_map { |pokemon| pokemon.skills_set.compact.map(&:db_symbol) }
        end
        @keep_panel.refresh_move_learnability(learnable)
        @merge_panel.refresh_move_learnability(learnable)
      end

      def refresh_inheritance
        @keep_panel.refresh_inheritance(merge_pokemon, @stat_mode)
        @merge_panel.refresh_inheritance(keep_pokemon, @stat_mode)
      end

      def refresh_status_text
        @status_text.text = status_message(fusion_status)
        apply_status_color
      end

      # @param status [Symbol] a fusion_status value
      # @return [String]
      def status_message(status)
        return ext_text(TEXT_FILE_ID, STATUS_TEXT_INDEXES[status])
      end

      # Colors the bottom status text: dimmed while it's just informational, normal once it
      # doubles as the "Fusionner" button (the cursor arrow shows whether it's focused)
      def apply_status_color
        if fusion_ready?
          @status_text.load_color(DEFAULT_COLOR)
        else
          @status_text.fill_color = Color.new(120, 120, 120)
          @status_text.outline_color = Color.new(40, 40, 40)
        end
      end
    end
  end
end
