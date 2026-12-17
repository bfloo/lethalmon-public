module GamePlay
  # Dev-only overlay showing the raw joystick axis/button state, live, to make it easy to tell
  # what a controller actually sends for a given input (e.g. whether a trigger is an axis or a
  # digital button) instead of having to guess through the KeyBinding capture UI.
  class JoystickDebug < BaseCleanUpdate::FrameBalanced
    # List of [name, Sf::Joystick axis constant] shown on screen
    AXES = [
      [:X, Sf::Joystick::X], [:Y, Sf::Joystick::Y], [:Z, Sf::Joystick::Z], [:R, Sf::Joystick::R],
      [:U, Sf::Joystick::U], [:V, Sf::Joystick::V], [:POV_X, Sf::Joystick::POV_X], [:POV_Y, Sf::Joystick::POV_Y]
    ]
    # Number of button rows per column before wrapping to a second column
    BUTTONS_PER_COLUMN = 16

    def update_inputs
      @running = false if Input.trigger?(:B) || Input::Keyboard.press?(Input::Keyboard::Escape)
      return true
    end

    def update_graphics
      joy = Input.main_joy
      connected = Sf::Joystick.connected?(joy)
      @status_text.text = connected ? "Joystick #{joy} connected" : "Joystick #{joy} not connected"
      AXES.each_with_index do |(name, axis), i|
        @axis_texts[i].text = format('%<name>s: %<val>6.1f', name: name, val: Sf::Joystick.axis_position(joy, axis))
      end
      # Derived virtual-key state actually used by the game (compare against the raw Z axis above
      # to tell whether Input's on_axis_moved pipeline is keeping up with the controller or not).
      @derived_text.text = format('L2 press?=%<l2>s  R2 press?=%<r2>s', l2: Input.press?(:L2), r2: Input.press?(:R2))
      button_count = connected ? Sf::Joystick.button_count(joy) : 0
      @button_texts.each_with_index do |text, i|
        text.text = i < button_count ? "Btn #{i}: #{Sf::Joystick.press?(joy, i) ? 'PRESSED' : '-'}" : String.new
      end
      return true
    end

    private

    def create_graphics
      create_viewport
      @stack = UI::SpriteStack.new(@viewport)
      @status_text = @stack.add_text(4, 4, 300, 16, String.new, color: 9)
      @axis_texts = AXES.each_index.map { |i| @stack.add_text(4, 24 + i * 16, 160, 16, String.new, color: 9) }
      @derived_text = @stack.add_text(4, 24 + AXES.size * 16 + 8, 300, 16, String.new, color: 10)
      @button_texts = Array.new(Sf::Joystick::BUTTON_COUNT) do |i|
        column = i / BUTTONS_PER_COLUMN
        row = i % BUTTONS_PER_COLUMN
        @stack.add_text(180 + column * 110, 24 + row * 13, 108, 13, String.new, color: 9)
      end
    end
  end
end

Scheduler.add_proc(:on_update, :any, 'JoystickDebug shortcut', 0) do
  unless PSDK_CONFIG.release? || $scene.class == GamePlay::JoystickDebug
    if Input::Keyboard.press?(Input::Keyboard::F2) && !KeyBindingShortcutGuard.message_pending?
      GamePlay::JoystickDebug.new.main
      Graphics.transition
    end
  end
end
