module GamePlay
  # Extension of GamePlay::KeyBinding adding support for the second page of
  # keys introduced in "101 KeyBindingViewer_Pages.rb" (L, R, L2, R2, START,
  # SELECT, HOME): page switching (via L/R or a mouse click on the page
  # indicator), a per-row "reset to default" action (Y), and widening the
  # conflict check / persistence to those keys.
  class KeyBinding
    remove_const(:KEYS_TO_CHECK) if const_defined?(:KEYS_TO_CHECK)
    # List of keys to check when trying to overwrite an input (now covers both pages)
    KEYS_TO_CHECK = %i[A B X Y UP DOWN RIGHT LEFT L R L2 R2 START SELECT HOME]

    # Guarded so that a script reload (dev hot-reload, F12 soft reset, ...) can't re-alias the
    # already-overridden update_navigation_input onto itself, which would recurse forever.
    unless private_method_defined?(:update_navigation_input_without_pages)
      alias_method :update_navigation_input_without_pages, :update_navigation_input
      private :update_navigation_input_without_pages
    end

    private

    # Update the inputs during the navigation, adding the page switch and the "reset to default"
    # action on top of the base behavior
    def update_navigation_input
      direction = navigation_page_direction
      if direction != 0
        @ui.page = (@ui.page + direction) % @ui.page_count
        return
      end
      return reset_current_row_to_default if Input.trigger?(:Y)

      update_navigation_input_without_pages
    end

    # Direction requested by the player to change page (-1, 0 or 1), from the keyboard (L/R) or a
    # mouse click on the page navigation icons
    # @return [Integer]
    def navigation_page_direction
      return -1 if Input.trigger?(:L)
      return 1 if Input.trigger?(:R)

      @ui.page_switch_request
    end

    # Reset the currently highlighted row's key to its factory default binding, after asking for
    # confirmation.
    def reset_current_row_to_default
      key = @ui.current_row_key
      # display_message treats the last choice as the cancel one (B): "Cancel" has to stay last
      choice = display_message_and_wait(ext_text(8995, 17), 2, ext_text(8995, 18), ext_text(8998, 32))
      return if choice == 1

      default = Input::DEFAULT_KEYS_SNAPSHOT[key]
      return unless default

      Input::Keys[key].clear
      Input::Keys[key].concat(default)
      play_decision_se
      @ui.update
    end

    class << self
      # Perform the internal operation of loading the inputs
      #
      # Overridden to load every page of UI::KeyBindingViewer::PAGES instead of
      # only the base page: an old input.json missing the newer keys simply
      # leaves them on their Input::Keys default (see 001 Input.rb), the
      # `next unless` guard below is what makes this backward compatible.
      def load_inputs_internal
        data = JSON.parse(File.read(input_filename), { symbolize_names: true })
        raise 'Bad Input data' unless data.is_a?(Hash)

        UI::KeyBindingViewer::PAGES.each do |page_keys|
          page_keys.each do |infos|
            key = infos[0]
            next unless (key_values = data[key]) && key_values.is_a?(Array)

            # v&.to_i (not v.to_i): nil.to_i is 0, which would turn L2/R2's "no button" (nil)
            # slot into a real, colliding scancode/button value after a JSON round-trip.
            Input::Keys[key].clear
            Input::Keys[key].concat(key_values.collect { |v| v&.to_i })
          end
        end
        Input.main_joy = data[:main_joy] || Input.main_joy
        Input.x_axis = Input.const_get(data[:x_axis]) if is_axis_valid?(data, :x_axis)
        Input.y_axis = Input.const_get(data[:y_axis]) if is_axis_valid?(data, :y_axis)
      end

      # Save the inputs in the right file (every page of UI::KeyBindingViewer::PAGES)
      def save_inputs
        data = { main_joy: Input.main_joy }
        data[:x_axis] = Input.constants.find { |e| Input.const_get(e) == Input.x_axis }
        data[:y_axis] = Input.constants.find { |e| Input.const_get(e) == Input.y_axis }
        UI::KeyBindingViewer::PAGES.each do |page_keys|
          page_keys.each { |infos| data[infos[0]] = Input::Keys[infos[0]].clone }
        end
        File.open(input_filename, 'w') { |f| JSON.dump(data, f) }
      end
    end
  end
end
