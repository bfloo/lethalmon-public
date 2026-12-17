module GamePlay
  class Summary
    remove_const :ACTIONS
    # Actions to do on the button according to the actual ID state of the buttons
    ACTIONS = [
      %i[mouse_next mouse_left mouse_right mouse_quit],
      %i[mouse_next mouse_left mouse_right mouse_quit],
      %i[mouse_a mouse_left mouse_right mouse_quit],
      %i[mouse_a object_id object_id mouse_cancel],
      %i[mouse_a object_id object_id mouse_cancel],
      %i[object_id object_id object_id mouse_quit],
      %i[mouse_a mouse_left mouse_right mouse_quit],
      %i[mouse_a object_id object_id mouse_cancel],
      %i[mouse_a mouse_left mouse_right mouse_quit],
      %i[object_id object_id object_id mouse_cancel],
      %i[object_id object_id object_id mouse_cancel]
    ]

    # Module handling the mouse on the Evolutions and the learnable moves pages
    module EvolutionMouse
      # Update the mouse
      # @param _moved [Boolean] if the mouse moved during the current frame
      def update_mouse(_moved)
        super
        update_mouse_evolution_rows
        update_mouse_movepool
      end

      private

      # Update the mouse action inside the moves buttons
      def update_mouse_move_button
        return unless @index == 2

        @uis[@index].skills.each_with_index do |skill, index|
          update_mouse_in_skill_button(skill, index)
        end
      end

      # Update the mouse action inside the evolution list
      def update_mouse_evolution_rows
        return unless @index == 3

        hovered = @uis[3].index_at_mouse
        return unless hovered

        @uis[3].index = hovered if Mouse.moved
        return unless Mouse.trigger?(:LEFT)

        @uis[3].index = hovered
        return if @selecting_evolution || @uis[3].count < 2

        play_decision_se
        @selecting_evolution = true
        update_ctrl_state
      end

      # Update the mouse action inside the learnable moves page
      def update_mouse_movepool
        return unless @index == MOVEPOOL_PAGE
        return unless @uis[MOVEPOOL_PAGE].update_mouse

        play_cursor_se
      end

      # Action performed when the player press on the [A] button with the mouse
      def mouse_a
        return toggle_evolution_list if @index == 3
        return advance_movepool_step if @index == MOVEPOOL_PAGE

        return super
      end

      # Action performed when the player press on the [<] button with the mouse
      def mouse_left
        return if @mode == :skill || @pokemon.egg?

        play_decision_se
        step_page(-1)
      end

      # Action performed when the player press on the [>] button with the mouse
      def mouse_right
        return if @mode == :skill || @pokemon.egg?

        play_decision_se
        step_page(1)
      end

      # Show the next available page in the given direction
      # @param direction [Integer] -1 or 1
      def step_page(direction)
        @index = neighbour_page(direction)
        update_ui_visibility
      end

      # Action performed when the player press on the [B] quit button with the mouse
      def mouse_quit
        play_cancel_se
        @skill_selected = -1
        @running = false
      end

      # Action performed when the player press on the [B] cancel button with the mouse
      def mouse_cancel
        return back_movepool_step if @movepool_step

        play_cancel_se
        @skill_selected = -1
        if @selecting_evolution
          @selecting_evolution = false
        elsif @skill_index >= 0
          @uis[@index].skills[@skill_index].moving = false
          @skill_index = -1
        else
          @running = false unless @selecting_move
          @selecting_move = false
        end
        update_ctrl_state
      end
    end

    prepend EvolutionMouse
  end
end
