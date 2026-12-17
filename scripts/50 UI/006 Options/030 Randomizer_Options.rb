module GamePlay
  class RandomizerOptions
    # Lethalmon version of the Randomizer options menu (scripts/01 Randomizer/10 Options): look of the game Options
    # (012 Options_Scene), a help button (X) opening the help page (031 Randomizer_Help), a confirm button (A) keeping
    # the settings and a quit button (B) cancelling them (the game configuration tells which one was used, #confirmed?)
    module LethalmonOptions
      # Create a new RandomizerOptions scene, remembering the settings to restore when quitting
      def initialize
        super
        @initial_values = @options.transform_values(&:current_value)
        @confirmed = false
      end

      # Tell if the player left the menu with the confirm button rather than the quit one
      # @return [Boolean]
      def confirmed?
        return @confirmed
      end

      # Update the options input
      # @return [Boolean]
      def update_inputs
        return show_explanation if Input.trigger?(:X)
        return confirm_options if Input.trigger?(:A)
        return quit_options if Input.trigger?(:B)

        return super
      end

      # Update the mouse interactions: confirm (A), help (X) and quit (B) buttons
      # @param moved [Boolean] if the mouse moved durring the frame
      # @return [Boolean]
      def update_mouse(moved)
        update_mouse_ctrl_buttons(@base_ui.ctrl, [:confirm_options, :show_explanation, nil, :quit_options])
        return false
      end

      private

      def button_texts
        return [ext_text(GameConfig::TEXT_FILE_ID, 64), ext_text(PFM::Randomizer::TEXT_FILE_ID, 25), nil, ext_text(9000, 115)]
      end

      # Keep the settings and quit the scene
      # @return [false]
      def confirm_options
        play_decision_se
        @confirmed = true
        return save_options
      end

      # Restore the settings the menu was opened with and quit the scene
      # @return [false]
      def quit_options
        play_cancel_se
        @options.each do |name, option|
          option.update_value(@initial_values[name]) if option.current_value != @initial_values[name]
        end
        @confirmed = false
        return @running = false
      end

      def create_base_ui
        @base_ui = UI::OptionsUI.new(@viewport, button_texts)
      end

      def create_buttons
        super
        @arrow.x += 1
      end

      # Replaces the plugin frame by the titled one of the game Options
      def create_frame
        @frame = Sprite.new(@viewport).set_bitmap('options/frame_load', :interface)
        @text = UI::SpriteStack.new(@viewport)
        @text.add_text(239, 5, 0, 16, ext_text(PFM::Randomizer::TEXT_FILE_ID, 21), 1, 1, color: 32)
      end

      # Open the help page telling what the settings of the options mean
      # @return [false]
      def show_explanation
        play_decision_se
        call_scene(RandomizerHelp)
        return false
      end
    end

    prepend LethalmonOptions
    # Prepended last so its create_frame adds the scrollbar after the frame above (015 Options_Scrollbar)
    prepend OptionsScrollbar
  end
end
