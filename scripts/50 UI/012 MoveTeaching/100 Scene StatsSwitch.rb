module GamePlay
  class MoveTeaching
    # Key used to switch between the learning page and the stats page
    STATS_TOGGLE_KEY = :Y
    # Vertical offset applied to the learning UI to free the bottom bar zone
    UI_Y_OFFSET = -8

    remove_const :AIU_KEY2METHOD
    # List of methods associated to the inputs
    AIU_KEY2METHOD = {
      UP: :action_up, DOWN: :action_down, LEFT: :action_left, RIGHT: :action_right,
      A: :action_a, B: :action_b, STATS_TOGGLE_KEY => :action_y
    }

    # Create the differents graphics of the UI
    def create_graphics
      @showing_stats = false
      super()
      create_background
      create_window
      create_pokemon_infos
      create_skill_description
      create_skills
      shift_learning_ui
      create_stats_page
      create_option_bar
      self.ui_visibility = false
    end

    # Set the visibility ON (the bar also stays visible while the stats page is shown)
    def ui_visibility=(visible)
      @base_ui.visible = visible
      @pokemon_infos.visible = visible
      @skill_description.visible = visible
      @skill_set.each { |sprite| sprite.visible = visible }
      @option_bar&.visible = !!(visible || @showing_stats)
    end

    # Update the graphics every frame
    def update_graphics
      @stats_ui.update if @showing_stats
    end

    # Update inputs every frame
    def update_inputs
      return message_start if @state == :start
      return false unless @state == :move_choice
      return update_stats_inputs if @showing_stats

      return update_buttons_inputs
    end

    # Function responsive of updating the mouse
    def update_mouse(moved)
      if Mouse.trigger?(:LEFT) && @option_bar.toggle_button_mouse_in?
        action_y
        return false
      end
      return true unless moved || Mouse.trigger?(:LEFT)

      old_index = @index
      @skill_set.each_with_index do |skill, index|
        next unless skill.simple_mouse_in?

        @index = index
        swap_buttons(old_index)
        action_a unless moved
        break
      end
    end

    private

    # Create the background: core blurred screenshot for the learning page, plus a
    # static background (same as UI::SummaryUI) shown only behind the stats page
    def create_background
      add_disposable @background = UI::BlurScreenshot.new(@viewport, @__last_scene)
      @stats_background = Sprite.new(@viewport).set_bitmap('tcard/load_background', :interface)
      @stats_background.visible = false
    end

    # Shift the whole learning UI up to free the bottom bar zone
    def shift_learning_ui
      [@base_ui, @pokemon_infos, @skill_description, *@skill_set].each do |stack|
        stack.move(0, UI_Y_OFFSET)
      end
    end

    # Create the stats page (summary top + stats), hidden by default
    def create_stats_page
      @stats_top = UI::Summary_Top.new(@viewport)
      @stats_ui = UI::Summary_Stat.new(@viewport)
      @stats_top.visible = false
      @stats_ui.visible = false
    end

    # Create the bottom option bar, hidden by default
    def create_option_bar
      @option_bar = UI::MoveTeaching::OptionBar.new(@viewport)
      @option_bar.visible = false
    end

    # Inputs while the stats page is shown: A is deliberately ignored (no forget).
    # Always returns false so BaseCleanUpdate skips update_mouse (hidden slots).
    def update_stats_inputs
      if Input.trigger?(:B)
        play_cancel_se
        toggle_stats_page
      elsif Input.trigger?(STATS_TOGGLE_KEY) || (Mouse.trigger?(:LEFT) && @option_bar.toggle_button_mouse_in?)
        action_y
      end
      return false
    end

    # Update buttons inputs
    def update_buttons_inputs
      old_index = @index
      unless automatic_input_update(AIU_KEY2METHOD)
        # swap_buttons would force the selector visible on top of the stats page
        swap_buttons(old_index) unless @showing_stats
        return false
      end

      return true
    end

    # Action when the stats toggle key is pressed
    def action_y
      play_decision_se
      toggle_stats_page
    end

    # Switch between the learning page and the stats page
    def toggle_stats_page
      @showing_stats = !@showing_stats
      if @showing_stats
        self.ui_visibility = false
        @stats_background.visible = true
        @stats_top.visible = true
        @stats_ui.visible = true
        # data= after visible=: SpriteStack#visible= unhides every child and
        # Summary_Top#data= re-hides the conditional ones (gender/item/star/pokerus)
        @stats_top.data = @pokemon
        @stats_ui.data = @pokemon
      else
        @stats_background.visible = false
        @stats_top.visible = false
        @stats_ui.visible = false
        show_ui
      end
      @option_bar.mode = @showing_stats ? :stats : :moves
    end
  end
end
