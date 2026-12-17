module GamePlay
  # Main menu UI
  class Menu < BaseCleanUpdate
    remove_const :ENTERING_ANIMATION_OFFSET
    remove_const :ENTERING_ANIMATION_DURATION
    # Entering - leaving animation offset
    ENTERING_ANIMATION_OFFSET = 0
    # Entering - leaving animation duration
    ENTERING_ANIMATION_DURATION = 0.2
    COLUMNS = 3
    # Position of the planet illustration, shown in the button slot left empty when the PC button is hidden
    # (row 1, col 2 of the 3x2 button grid, centered on the 80x80 spritesheet frame). Tweak here if the
    # placement needs to be adjusted visually.
    PLANET_DISPLAY_COORDINATE = [230, 125]
    # Create all the graphics
    def create_graphics
      create_viewport
      create_background
      create_option_bar
      create_buttons
      create_planet_display
      init_entering
    end

    # Create the background image (blur)
    def create_background
      add_disposable(@background = UI::BlurGaussian.new(@viewport, @__last_scene))
      @background.opacity = 0
    end

    def create_option_bar
      @option_bar = UI::MenuOptionBar.new(@viewport)
      @option_bar.opacity = 0
    end

    # Create the menu buttons
    def create_buttons
      # @type [Array<UI::PSDKMenuButtonBase>]
      @buttons = @image_indexes.map.with_index do |real_index, i|
        klass = BUTTON_OVERWRITES[real_index]&.call || UI::PSDKMenuButtonBase
        next klass.new(@viewport, real_index, i)
      end
      @buttons.each { |button| button.opacity = 0 }
      @buttons.each { |button| button.visible = false }
    end

    # Whether the planet illustration should be shown instead of the PC button
    # (during an expedition, when the PC is not reachable)
    def show_planet_display?
      $game_switches[Yuki::Sw::In_Dungeon] && !$game_switches[Yuki::Sw::PC_Authorized]
    end

    # Create the animated planet illustration shown in place of the PC button while exploring
    def create_planet_display
      return unless show_planet_display?

      zone = $env.current_zone_data
      dungeon = Dungeon.get_by_id($game_variables[999])
      asset_name = zone&.db_symbol
      planet_name = dungeon ? Dungeon.display_name(dungeon) : zone&.name
      @planet_display = UI::MenuPlanetDisplay.new(@viewport, *PLANET_DISPLAY_COORDINATE, asset_name, planet_name)
      @planet_display.opacity = 0
      @planet_display.visible = false
    end

    def create_menu_disabled
      @menu_disabled = []

      if $actors.empty?
        @menu_disabled << UI::MenuDisabled.new(@viewport)
        @menu_disabled.last.x = 125
        @menu_disabled.last.y = 25
      end

      if !$game_switches[Yuki::Sw::Pokedex]
        @menu_disabled << UI::MenuDisabled.new(@viewport)
        @menu_disabled.last.x = 27
        @menu_disabled.last.y = 25
      end

      if !$game_switches[400]
        @menu_disabled << UI::MenuDisabled.new(@viewport)
        @menu_disabled.last.x = 27
        @menu_disabled.last.y = 125
      end
    end

    def open_extraction
      $game_temp.common_event_id = Game_CommonEvent::EXTRACTION
    end

    def open_title_screen
      $game_temp.common_event_id = Game_CommonEvent::TITLE_SCREEN
    end

    def open_pc
      GamePlay.open_pokemon_storage_system
    end

    def update_inputs
      return false if @entering || @quiting

      old_index = @index
      total_lines = (@buttons.size.to_f / COLUMNS).ceil

      case
      when Input.trigger?(:UP)
        if total_lines > 1
          new_index = @index - COLUMNS
          @index = new_index if new_index >= 0 && valid_index?(new_index)
        end
      when Input.trigger?(:DOWN)
        if total_lines > 1
          new_index = @index + COLUMNS
          if new_index < @max_index && valid_index?(new_index)
            @index = new_index
          elsif valid_index?(@max_index)
            @index = @max_index
          end
        end
      when Input.trigger?(:LEFT)
        new_index = @index - 1
        @index = new_index if @index % COLUMNS != 0 && valid_index?(new_index)
      when Input.trigger?(:RIGHT)
        new_index = @index + 1
        @index = new_index if new_index < @buttons.size && valid_index?(new_index)
      when Input.trigger?(:A)
        action if valid_index?(@index)
      when Input.trigger?(:B)
        Audio.se_play('audio/se/ui-menu-close')
        @quiting = true
      when Input.trigger?(:Y)
        @buttons.each { |button| button.visible = false }
        @option_bar.visible = false
        open_save
      when Input.trigger?(:X)
        if $game_switches[Yuki::Sw::In_Dungeon]
          @quiting = true
          open_extraction
        else
          @quiting = true
          open_title_screen
        end
      when Input.trigger?(:R)
        GamePlay.open_quest_ui
      else
        return true
      end

      if old_index != @index
        play_cursor_se
        update_buttons
      end

      return false
    end

    def valid_index?(idx)
      button = @buttons[idx]
      button && button.visible
    end

    def create_entering_animation
      ya = Yuki::Animation
      @buttons.each { |button| button.visible = true }
      @option_bar.visible = true
      button_animations = @buttons.map { |button| ya.opacity_change(ENTERING_ANIMATION_DURATION, button, 0, 255) }
      planet_animations = []
      if @planet_display
        @planet_display.visible = true
        planet_animations << ya.opacity_change(ENTERING_ANIMATION_DURATION, @planet_display, 0, 255)
      end
      return ya.parallel(ya.opacity_change(ENTERING_ANIMATION_DURATION, @background, 0, 255), ya.opacity_change(ENTERING_ANIMATION_DURATION, @option_bar, 0, 255), *button_animations, *planet_animations).start
    end

    def create_quitting_animation
      @__last_scene.spriteset.visible = true if @__last_scene.is_a?(Scene_Map) && !@animation
      @buttons.each { |button| button.selected = false }
      @option_bar.visible = false
      ya = Yuki::Animation
      button_animations = @buttons.map { |button| ya.opacity_change(ENTERING_ANIMATION_DURATION, button, 255, 0) }
      planet_animations = @planet_display ? [ya.opacity_change(ENTERING_ANIMATION_DURATION, @planet_display, 255, 0)] : []
      return ya.parallel(ya.opacity_change(ENTERING_ANIMATION_DURATION, @background, 255, 0), ya.opacity_change(ENTERING_ANIMATION_DURATION, @option_bar, 255, 0), *button_animations, *planet_animations).start
    end

    # Update the graphics (overridden to also tick the planet illustration's animation)
    def update_graphics
      if @entering
        update_entering_animation
      elsif @quiting
        update_quitting_animation
      else
        @buttons.each(&:update)
        @planet_display&.update
      end
    end

    clear_previous_registers
    register_button(:open_party) { $actors.any? }
    register_button(:open_bag) { !$bag.locked }
    register_button(:open_pc) { $game_switches[Yuki::Sw::PC_Authorized] }
    register_button(:open_tcard) { true }
    register_button(:open_save) { false }
    register_button(:open_dex) { $game_switches[Yuki::Sw::Pokedex] }
    register_button(:open_option) { true }
    register_button(:open_quit) { false }
  end
end

module GamePlay
  class << self
    # Open the menu class
    # @yieldparam menu_scene [MenuMixin]
    def open_menu(&block)
      Audio.se_play('audio/se/ui-menu-open')
      current_scene.call_scene(menu_class, &block)
    end
  end
end