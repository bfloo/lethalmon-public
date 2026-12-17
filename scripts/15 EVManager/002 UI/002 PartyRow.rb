module UI
  module EVManager
    # Top row showing party Pokemon slots centered horizontally, with LEFT/RIGHT arrows
    class PartyRow < SpriteStack
      # @param viewport [Viewport]
      # @param y [Integer] base y position
      def initialize(viewport, y)
        super(viewport, 0, y, default_cache: :interface)
        @slots = []
        @icons = []
        @active = false
        create_party_graphics
      end

      # Toggle active state (when cursor is on the party row)
      # @param value [Boolean]
      def active=(value)
        @active = value
        @left_arrow.visible = value
        @right_arrow.visible = value
      end

      # Find which party slot the mouse is hovering
      # @return [Integer, nil] the slot index or nil
      def find_hovered_index
        @slots.each_with_index do |slot, index|
          next unless slot.visible

          return index if slot.simple_mouse_in?
        end

        return nil
      end

      # Refresh the party display with centered slots
      # @param party [Array<PFM::Pokemon>] the party array
      # @param selected_index [Integer] currently selected Pokemon index
      def refresh(party, selected_index)
        party_size = party.size.clamp(0, 6)
        total_width = (party_size - 1) * SLOT_SPACING + SLOT_WIDTH
        start_x = (Composition::SCREEN_WIDTH - total_width) / 2

        party_size.times do |index|
          slot_x = start_x + index * SLOT_SPACING
          @slots[index].set_position(slot_x, @y)
          @slots[index].visible = true
          @slots[index].set_rect_div(index == selected_index ? 1 : 0, 0, 2, 1)
          update_icon(index, party[index], slot_x)
        end

        (party_size...6).each do |index|
          @slots[index].visible = false
          @icons[index].visible = false
        end

        # Reposition arrows around the centered slots, vertically centered with slots
        arrow_y = @y + (SLOT_HEIGHT - 16) / 2
        @left_arrow.x = start_x - 12
        @left_arrow.y = arrow_y
        @right_arrow.x = start_x + total_width + 5
        @right_arrow.y = arrow_y
      end

      # Update icon animations each frame
      def update
        @icons.each(&:update)
      end

      private

      def create_party_graphics
        @left_arrow = add_text(0, 3, 12, 16, '<', 0, nil, color: 10)
        @left_arrow.visible = false

        6.times do |_index|
          slot = add_sprite(0, 0, 'ev_manager/party_slot')
          slot.set_rect_div(0, 0, 2, 1)
          slot.visible = false
          @slots << slot

          icon = PokemonIconSprite.new(@viewport, false)
          icon.visible = false
          push_sprite(icon)
          @icons << icon
        end

        @right_arrow = add_text(0, 3, 12, 16, '>', 0, nil, color: 10)
        @right_arrow.visible = false
      end

      # Update icon bitmap and center it within its slot
      # @param index [Integer] slot index
      # @param pokemon [PFM::Pokemon] the pokemon
      # @param slot_x [Integer] absolute x position of the slot
      def update_icon(index, pokemon, slot_x)
        icon = @icons[index]
        return unless icon

        icon.data = pokemon
        return unless icon.visible && icon.bitmap

        # Frame dimensions (SpriteSheet 2x1: frame width = bitmap.width / 2)
        frame_width = icon.bitmap.width / 2
        frame_height = icon.bitmap.height
        icon.set_position(
          slot_x + (SLOT_WIDTH - frame_width) / 2,
          @y + (SLOT_HEIGHT - frame_height) / 2
        )
      end
    end
  end
end
