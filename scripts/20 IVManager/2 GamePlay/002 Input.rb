module GamePlay
  class IVManager
    # Key-to-method mapping for automatic input update (button actions only)
    AIU_KEY2METHOD = {
      A: :action_a,
      X: :action_x,
      Y: :action_y,
      B: :action_b
    }

    # Process all keyboard inputs for the scene
    # @return [Boolean] whether the next update step can proceed
    def update_inputs
      return false unless @composition.done?
      return false unless automatic_input_update(AIU_KEY2METHOD)

      return update_navigation
    end

    private

    # Handle directional inputs with mode-aware behavior
    # - Party mode: LEFT/RIGHT switch Pokemon, DOWN goes to stats
    # - Stat mode: UP/DOWN navigate stats (UP from 0 goes to party), LEFT/RIGHT modify IVs
    # @return [Boolean] false if input was consumed, true otherwise
    def update_navigation
      return update_party_navigation if @composition.cursor_mode == :party

      return update_stat_navigation
    end

    # Handle navigation when cursor is on the party row
    # @return [Boolean]
    def update_party_navigation
      if Input.repeat?(:LEFT) && @composition.party_size > 1
        play_cursor_se
        @composition.select_pokemon(@composition.party_index - 1)
        return false
      end

      if Input.repeat?(:RIGHT) && @composition.party_size > 1
        play_cursor_se
        @composition.select_pokemon(@composition.party_index + 1)
        return false
      end

      if Input.repeat?(:DOWN)
        play_cursor_se
        @composition.select_mode(:stat)
        return false
      end

      return true
    end

    # Handle navigation when cursor is on the stat rows
    # @return [Boolean]
    def update_stat_navigation
      if Input.repeat?(:UP)
        if @composition.stat_index <= 0
          play_cursor_se
          @composition.select_mode(:party)
        else
          play_cursor_se
          @composition.select_stat(@composition.stat_index - 1)
        end

        return false
      end

      if Input.repeat?(:DOWN) && @composition.stat_index < STAT_COUNT - 1
        play_cursor_se
        @composition.select_stat(@composition.stat_index + 1)
        return false
      end

      if Input.repeat?(:LEFT)
        play_cursor_se if @composition.decrease_iv(IV_STEP)
        return false
      end

      if Input.repeat?(:RIGHT)
        play_cursor_se if @composition.increase_iv(IV_STEP)
        return false
      end

      return true
    end

    # Set selected stat to maximum IV (31) — A button
    def action_a
      return if @composition.cursor_mode == :party

      play_cursor_se if @composition.maximize_iv
    end

    # Set selected stat to zero IV — X button
    def action_x
      return if @composition.cursor_mode == :party

      play_cursor_se if @composition.reset_iv
    end

    # Apply all changes and exit (Y button) with confirmation and payment
    def action_y
      unless @composition.modified?
        display_message_and_wait(iv_text(9))
        return
      end

      cost = @composition.total_cost
      if cost > 0
        unless @composition.affordable?
          display_message_and_wait(iv_text(11))
          return
        end

        confirm_text = format(iv_text(12), cost: cost)
        choice = display_message_and_wait(confirm_text, 1, ext_text(311_110, 1), ext_text(311_110, 2))
        return unless choice == 0

        Audio.se_play("audio/se/purchase_sound")
        display_message_and_wait(ext_text(23, 53))
        PFM.game_state.lose_money(cost)
      else
        # cost == 0: changes that cancel each other out (e.g. raised then lowered back)
        choice = display_message_and_wait(iv_text(5), 1, ext_text(311_110, 1), ext_text(311_110, 2))
        return unless choice == 0

        play_decision_se
      end

      @composition.apply_all_changes
      @running = false
    end

    # Quit and discard changes (B button) with confirmation if changes exist
    def action_b
      if @composition.modified?
        choice = display_message_and_wait(iv_text(4), 1, ext_text(311_110, 1), ext_text(311_110, 2))
        return unless choice == 0
      end

      play_cancel_se
      @running = false
    end
  end
end