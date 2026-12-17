module UI
  module Fusion
    # One column showing a single parent Pokemon: icon, name, gender, nature, ability, IV/EV rows and its 4 moves
    class SlotPanel < SpriteStack
      # @return [PFM::Pokemon, nil]
      attr_reader :pokemon
      # @return [Array<MoveRow>]
      attr_reader :move_rows

      # @param viewport [Viewport]
      # @param x [Integer]
      # @param y [Integer]
      # @param placeholder_text [String] text shown when no Pokemon is selected
      # @param is_keep [Boolean] whether this panel holds the Pokemon whose ability/nature/EVs are kept on fusion
      def initialize(viewport, x, y, placeholder_text, is_keep)
        super(viewport, x, y, default_cache: :interface)
        @placeholder_text = placeholder_text
        @is_keep = is_keep
        @stat_mode = :iv
        create_panel_graphics
        self.pokemon = nil
      end

      # Set the displayed Pokemon (or nil to show an empty slot)
      # @param creature [PFM::Pokemon, nil]
      def pokemon=(creature)
        @pokemon = creature
        @icon.data = creature
        @shiny_icon.visible = creature ? creature.shiny? : false
        @gender.data = creature
        @name_text.text = creature ? creature.given_name : @placeholder_text
        @nature_text.text = creature ? creature.nature_text : ''
        @ability_text.text = creature ? creature.ability_name : ''
        @stat_rows.each { |row| row.refresh(creature, @stat_mode) }
        refresh_move_rows
      end

      # Switch the stat display between IV and EV
      # @param mode [Symbol] :iv or :ev
      def stat_mode=(mode)
        @stat_mode = mode
        @stat_rows.each { |row| row.refresh(@pokemon, @stat_mode) }
      end

      # Highlight the information that will actually be passed on to the fused Pokemon
      # @param other_pokemon [PFM::Pokemon, nil] the Pokemon in the other slot
      # @param stat_mode [Symbol] :iv or :ev
      def refresh_inheritance(other_pokemon, stat_mode)
        unless @pokemon
          set_inherited(@name_text, false)
          set_inherited(@ability_text, false)
          set_inherited(@nature_text, false)
          @stat_rows.each { |row| row.inherited = false }
          return
        end

        # Identity, ability, nature and EVs always come from the kept Pokemon, regardless of the other slot
        set_inherited(@name_text, @is_keep)
        set_inherited(@ability_text, @is_keep)
        set_inherited(@nature_text, @is_keep)

        if stat_mode == :ev
          @stat_rows.each { |row| row.inherited = @is_keep }
        else
          @stat_rows.each_with_index do |row, index|
            row.inherited = iv_wins?(index, other_pokemon)
          end
        end
      end

      # Mark which of this panel's moves the fused baby species can learn
      # @param learnable_symbols [Array<Symbol>] db_symbols the baby species can learn
      def refresh_move_learnability(learnable_symbols)
        @move_rows.each do |row|
          row.learnable = row.move && learnable_symbols.include?(row.move)
        end
      end

      # @return [Array<Symbol>] db_symbols currently checked in this panel
      def selected_moves
        return @move_rows.select(&:selected?).map(&:move)
      end

      # Update icon animation each frame
      def update
        @icon.update
      end

      private

      # @return [Boolean] whether this panel's IV for the given stat index is the one kept by the fusion
      def iv_wins?(stat_index, other_pokemon)
        return false unless other_pokemon

        stat_key = STAT_KEYS[stat_index]
        own_value = @pokemon.send(:"iv_#{stat_key}")
        other_value = other_pokemon.send(:"iv_#{stat_key}")
        return own_value >= other_value
      end

      def set_inherited(text, inherited)
        text.load_color(inherited ? INHERITED_COLOR : DEFAULT_COLOR)
      end

      def create_panel_graphics
        @icon = PokemonIconSprite.new(@viewport, false)
        @icon.set_position(@x, @y)
        push_sprite(@icon)

        @shiny_icon = add_sprite(22, 2, 'shiny')
        @shiny_icon.visible = false

        @name_text = add_text(0, 2, PANEL_WIDTH, 12, '', 1, nil, color: DEFAULT_COLOR)
        @name_text.draw_shadow = false
        @gender = push(PANEL_WIDTH - 14, 2, nil, type: GenderSprite)
        @nature_text = add_text(34, NATURE_ROW_Y, PANEL_WIDTH - 34, 12, '', 0, nil, color: DEFAULT_COLOR)
        @nature_text.draw_shadow = false
        @ability_text = add_text(34, ABILITY_ROW_Y, PANEL_WIDTH - 34, 12, '', 0, nil, color: DEFAULT_COLOR)
        @ability_text.draw_shadow = false

        @stat_rows = Array.new(STAT_COUNT) do |index|
          row = StatRow.new(@viewport, @x, STAT_ROWS_Y + index * STAT_ROW_PITCH, index)
          push_sprite(row)
          row
        end

        @move_rows = Array.new(MAX_MOVES) do |index|
          row = MoveRow.new(@viewport, @x, MOVE_ROWS_Y + index * MOVE_ROW_PITCH)
          push_sprite(row)
          row
        end
      end

      def refresh_move_rows
        skills = @pokemon&.skills_set || []
        @move_rows.each_with_index do |row, index|
          row.skill = skills[index]
        end
      end
    end
  end
end
