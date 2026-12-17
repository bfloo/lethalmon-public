module UI
  module PlanetTicket
    # Master UI composition managing header and biome row slots as a rotating list.
    # The selected biome stays at the center slot (ACTIVE_SLOT_INDEX) while content
    # scrolls around it using Yuki::Animation for smooth transitions.
    class Composition < SpriteStack
      # @return [Integer] currently selected biome index (0-6)
      attr_reader :selected_index

      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport, 0, 0, default_cache: :interface)
        @selected_index = 0
        @animation_handler = Yuki::Animation::Handler.new
        create_all_graphics
        refresh_all_slots
      end

      # Update running animations
      def update
        return if @animation_handler.empty?

        @animation_handler.update
      end

      # Whether all animations have completed (blocks input while animating)
      # @return [Boolean]
      def done?
        return @animation_handler.done?
      end

      # Move selection to the previous biome with slide-down animation
      # @return [Boolean] true if the move was initiated
      def move_up
        return start_scroll(-1)
      end

      # Move selection to the next biome with slide-up animation
      # @return [Boolean] true if the move was initiated
      def move_down
        return start_scroll(1)
      end

      # Delta between the hovered slot and the center slot
      # @return [Integer, nil] negative = above center, positive = below, 0 = on selection, nil = no hover
      def mouse_delta_index
        @biome_slots.each_with_index do |slot, visual_index|
          next unless slot.visible

          return visual_index - ACTIVE_SLOT_INDEX if slot.hovered?
        end

        return nil
      end

      # @return [Symbol] the currently selected biome key
      def selected_biome
        return ENVIRONMENTS[@selected_index]
      end

      # @return [String] the localized name of the currently selected biome
      def selected_biome_name
        return ext_text(TEXT_FILE_ID, BIOME_NAME_BASE_ID + @selected_index)
      end

      private

      # Start a scroll animation in the given direction
      # @param direction [Integer] -1 (up/previous) or +1 (down/next)
      # @return [Boolean] true if the animation was started
      def start_scroll(direction)
        next_index = @selected_index + direction
        return false if next_index < 0 || next_index >= ENVIRONMENT_COUNT
        return false unless @animation_handler.done?

        @scroll_direction = direction
        ya = Yuki::Animation
        pitch_delta = -direction * BIOME_ROW_PITCH
        parallel_moves = ya.parallel(
          *@biome_slots.map { |slot| ya.move_discreet(SCROLL_TIMING, slot, slot.x, slot.y, slot.x, slot.y + pitch_delta, distortion: :SMOOTH_DISTORTION) }
        )
        animation = ya.player(parallel_moves, ya.send_command_to(self, :complete_scroll))
        animation.start
        @animation_handler[:scroll] = animation
        return true
      end

      # Callback after scroll animation completes (called via send_command_to)
      def complete_scroll
        @biome_slots.rotate!(@scroll_direction)
        @selected_index += @scroll_direction
        refresh_all_slots
      end

      # Refresh all slot positions, content, and visibility based on current selected_index
      def refresh_all_slots
        start_index = @selected_index - ACTIVE_SLOT_INDEX
        VISIBLE_SLOTS.times do |visual_index|
          slot = @biome_slots[visual_index]
          biome_index = start_index + visual_index
          slot.set_position(BIOME_ROWS_X, BIOME_ROWS_Y + visual_index * BIOME_ROW_PITCH)
          if biome_index < 0 || biome_index >= ENVIRONMENT_COUNT
            slot.visible = false
          else
            slot.visible = true
            slot.refresh(biome_index)
            slot.selected = (biome_index == @selected_index)
          end
        end
      end

      def create_all_graphics
        create_header
        create_biome_slots
      end

      def create_header
        @header = add_sprite(0, HEADER_Y, 'planet_ticket/header')
        @header.set_z(2)
        @header_text = add_text(0, 0, SCREEN_WIDTH, 14, ext_text(TEXT_FILE_ID, 2), 1, nil, color: 10)
        @header_text.z = 3
      end

      # Create fixed-position display slots for the rotating list
      def create_biome_slots
        @biome_slots = []
        VISIBLE_SLOTS.times do |slot_index|
          row_y = BIOME_ROWS_Y + slot_index * BIOME_ROW_PITCH
          slot = BiomeRow.new(@viewport, BIOME_ROWS_X, row_y)
          @biome_slots << slot
          push_sprite(slot)
        end
      end
    end
  end
end
