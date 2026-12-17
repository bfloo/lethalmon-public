module GamePlay
  class Summary
    # Module handling the inputs of the Evolutions and the learnable moves pages
    module EvolutionInputs
      # Update the graphics
      def update_graphics
        super
        @uis[3].update
      end

      private

      # Update the inputs in view mode
      def update_inputs_view
        case @index
        when 0, 1
          update_inputs_basic
        when 2
          update_inputs_skill_ui
        when 3
          update_inputs_evolution
        when MOVEPOOL_PAGE
          update_inputs_movepool
        end
        return true
      end

      # Update the basic inputs
      # @param allow_up_down [Boolean] if the player can press UP / DOWN in this method
      # @return [Boolean] if a key was pressed
      def update_inputs_basic(allow_up_down = true)
        allow_up_down &&= @party.size > 1
        if !@pokemon.egg? && !@selecting_move && !@selecting_evolution &&
           index_changed(:@index, :LEFT, :RIGHT, LAST_STATE)
          skip_unavailable_page
          update_ui_visibility
          return true
        elsif allow_up_down && index_changed(:@party_index, :UP, :DOWN, @party.size - 1)
          update_switch_pokemon
          return true
        elsif Input.trigger?(:B)
          play_cancel_se
          @skill_selected = -1
          @running = false
        end
        return false
      end

      # When the player wants to see another Pokemon
      def update_switch_pokemon
        @selecting_evolution = false
        @movepool_step = nil
        super
        ensure_available_page
      end

      # Go back to the first page if the current one is not available
      def ensure_available_page
        return if ui_available?(@uis[@index])

        @index = 0
        update_ui_visibility
      end

      # Update the inputs on the Evolutions page
      def update_inputs_evolution
        return if update_inputs_basic(!@selecting_evolution)

        @running = true if @selecting_evolution && !@running
        play_cursor_se if @selecting_evolution && @uis[3].update_index_inputs

        if Input.trigger?(:A)
          toggle_evolution_list
        elsif Input.trigger?(:B) && @selecting_evolution
          play_cancel_se
          @selecting_evolution = false
          update_ctrl_state
        end
      end

      # Open or close the evolution list
      def toggle_evolution_list
        return play_buzzer_se if @uis[3].count < 2

        play_decision_se
        @selecting_evolution = !@selecting_evolution
        update_ctrl_state
      end

      # Update the inputs on the learnable moves page
      def update_inputs_movepool
        return update_movepool_step if @movepool_step
        return if update_inputs_basic

        advance_movepool_step if Input.trigger?(:A)
      end

      # Update the inputs while choosing the category or scrolling the moves
      def update_movepool_step
        return back_movepool_step if Input.trigger?(:B)
        return advance_movepool_step if Input.trigger?(:A)

        delta = UI::Movepool.vertical_input
        return if delta == 0

        if @movepool_step == :category
          play_cursor_se
          @uis[MOVEPOOL_PAGE].step_category(delta)
        elsif @uis[MOVEPOOL_PAGE].scroll(delta)
          play_cursor_se
        end
      end

      # Go to the next step of the learnable moves page
      def advance_movepool_step
        page = @uis[MOVEPOOL_PAGE]
        case @movepool_step
        when nil
          return play_buzzer_se if page.empty?

          @movepool_step = :category
        when :category
          return play_buzzer_se if page.category_empty?

          @movepool_step = :scroll
        else
          return
        end
        play_decision_se
        update_ctrl_state
      end

      # Go to the previous step of the learnable moves page
      def back_movepool_step
        return unless @movepool_step

        play_cancel_se
        @movepool_step = @movepool_step == :scroll ? :category : nil
        update_ctrl_state
      end

      # Perform the task to do when the player press A on the skill ui
      def update_input_a_skill_ui
        return @selecting_move = true unless @selecting_move

        if @skill_index < 0
          @skill_index = @uis[@index].index
          @uis[@index].skills[@skill_index].moving = true
        else
          @uis[@index].skills[@skill_index].moving = false
          @pokemon.swap_skills_index(@uis[@index].index, @skill_index)
          @uis[2].data = @pokemon
          @skill_index = -1
        end
      end
    end

    prepend EvolutionInputs
  end
end
