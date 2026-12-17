module GamePlay
  # Game configuration scene shown at the start of a new game
  # Allows the player to configure difficulty, lives, auto-save, and starter type
  class GameConfig < BaseCleanUpdate::FrameBalanced
    # Create a new GameConfig scene
    def initialize
      super
      @config = {}
      build_options
    end

    # Update the config inputs
    def update_inputs
      return false if update_navigation
      return confirm_config if Input.trigger?(:A)

      return update_input_option_value
    end

    # Dispose the scene and its composition
    def dispose
      @composition.dispose
      super
    end

    # Update the config graphics
    def update_graphics
      @composition.update
    end

    private

    # Shortcut for GameConfig text lookups
    # @param text_id [Integer]
    # @return [String]
    def config_text(text_id)
      return ext_text(TEXT_FILE_ID, text_id)
    end

    # Build all option instances with their default values
    def build_options
      @config[:difficulty] = Option.new(
        type: :choice,
        values: %i[normal discovery speedrun hardcore randomizer],
        values_text: [config_text(47), config_text(46), config_text(67), config_text(69), ext_text(PFM::Randomizer::TEXT_FILE_ID, 21)],
        name: config_text(48),
        description: { discovery: config_text(65), normal: config_text(66), speedrun: config_text(68), hardcore: config_text(70),
                       randomizer: ext_text(PFM::Randomizer::TEXT_FILE_ID, 22) },
        default: :normal
      )

      @config[:lives] = Option.new(
        type: :choice,
        values: [0, 1, 3, 5],
        values_text: [config_text(56), config_text(55), config_text(54), config_text(53)],
        name: config_text(49),
        description: config_text(52),
        default: 5
      )

      @config[:auto_save] = Option.new(
        type: :choice,
        values: [true, false],
        values_text: [config_text(57), config_text(58)],
        name: config_text(50),
        description: config_text(59),
        default: false
      )

      @config[:starter_type] = Option.new(
        type: :choice,
        values: %i[classic random],
        values_text: [config_text(60), config_text(61)],
        name: config_text(51),
        description: { classic: config_text(62), random: config_text(63) },
        default: :classic
      )
    end

    # Compute the visible option order based on current difficulty
    # @return [Array<Symbol>]
    def visible_order
      order = OPTION_ORDER.dup
      difficulty = @config[:difficulty].current_value
      order.delete(:lives) if difficulty == :discovery
      order.delete(:lives) if difficulty == :hardcore
      # The Randomizer draws the starters itself
      order.delete(:starter_type) if difficulty == :randomizer
      return order
    end

    def create_graphics
      create_viewport
      @composition = Composition.new(@viewport, @config, visible_order, button_texts)
      Graphics.sort_z
    end

    # @return [Array<String, nil>] the button label texts
    def button_texts
      return [config_text(64), nil, nil, nil]
    end

    # Handle UP/DOWN navigation
    # @return [Boolean] true if input was consumed
    def update_navigation
      if Input.repeat?(:UP) && @composition.select_previous
        play_cursor_se
        return true
      end

      if Input.repeat?(:DOWN) && @composition.select_next
        play_cursor_se
        return true
      end

      return false
    end

    # Handle LEFT/RIGHT input to change option values
    # @return [Boolean]
    def update_input_option_value
      direction = nil
      direction = :next if Input.repeat?(:RIGHT)
      direction = :prev if Input.repeat?(:LEFT)
      return true if direction.nil?

      if @composition.change_value(direction)
        play_cursor_se
        @composition.rebuild(visible_order) if @composition.current_key == :difficulty
      else
        play_buzzer_se
      end
      return false
    end

    # Apply configuration values and transition to map
    # @return [false]
    def confirm_config
      play_cursor_se
      difficulty = @config[:difficulty].current_value
      return false if difficulty == :randomizer && !configure_randomizer

      if difficulty == :discovery
        $game_variables[113] = 6
        $game_variables[112] = 0
        $game_switches[Yuki::Sw::DISCOVERY_MODE] = true
      elsif difficulty == :hardcore
        $options.battle_mode = false
        $game_variables[113] = 0
        $game_variables[112] = 0
        $game_switches[Yuki::Sw::HARDCORE_MODE] = true
        $pokemon_party.level_max_limit = 16
      else
        lives = @config[:lives].current_value
        $game_variables[113] = lives
        $game_variables[112] = lives
      end

      $game_switches[Yuki::Sw::SPEEDRUN_MODE] = true if difficulty == :speedrun
      $game_switches[Yuki::Sw::RANDOMIZER_MODE] = true if difficulty == :randomizer
      $pokedex.wipe_all_entries if PokedexGlobal.local_pokedex?

      $options.auto_save = @config[:auto_save].current_value
      $game_switches[108] = visible_order.include?(:starter_type) && @config[:starter_type].current_value == :random
      $scene = Scene_Map.new
      return @running = false
    end

    # Enable every Randomizer module (seeded), then let the player adjust them in the Randomizer's own options menu
    # @return [Boolean] if the player confirmed the settings (quitting the menu disables the Randomizer and brings
    #   the player back to this scene)
    def configure_randomizer
      randomizer = PFM.game_state.randomizer
      randomizer.enable_all
      confirmed = false
      call_scene(GamePlay.randomizer_options_class) { |scene| confirmed = scene.confirmed? }
      randomizer.disable_all unless confirmed
      return confirmed
    end
  end
end
