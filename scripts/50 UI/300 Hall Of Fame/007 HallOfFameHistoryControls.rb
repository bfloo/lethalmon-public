module GamePlay
  module HallOfFameHistory
    private

    def create_hall_of_fame_history_controls
      @hall_of_fame_history_buttons = [
        UI::Hall_of_Fame::History_Control_Button.new(@viewport, 0, :LEFT),
        UI::Hall_of_Fame::History_Control_Button.new(@viewport, 1, :RIGHT)
      ]
      @hall_of_fame_history_buttons[0].text = hall_of_fame_previous_button_text
      @hall_of_fame_history_buttons[1].text = hall_of_fame_next_button_text
      @hall_of_fame_history_buttons.each { |button| button.z = 10_001 }

      @hall_of_fame_history_counter = Text.new(0, @viewport, 246, 13, 52, 16, '', 2, 1, 20)
      @hall_of_fame_history_counter.z = 10_001
      @hall_of_fame_history_counter.outline_thickness = 0
      @hall_of_fame_history_counter.draw_shadow = false
    end

    def refresh_hall_of_fame_history_controls
      return unless @hall_of_fame_history_buttons

      @hall_of_fame_history_buttons[0].opacity = can_show_previous_hall_of_fame_history_victory? ? 255 : 128
      @hall_of_fame_history_buttons[1].opacity = can_show_next_hall_of_fame_history_victory? ? 255 : 128
      @hall_of_fame_history_counter.text = hall_of_fame_history_counter_text if @hall_of_fame_history_counter
    end

    def hall_of_fame_history_counter_text
      format('%<index>d/%<count>d', index: @hall_of_fame_history_index + 1, count: @hall_of_fame_history_victories.size)
    end

    def handle_hall_of_fame_history_navigation_input
      if Input.trigger?(:LEFT)
        show_previous_hall_of_fame_history_victory
        return true
      elsif Input.trigger?(:RIGHT)
        show_next_hall_of_fame_history_victory
        return true
      end

      return false
    end

    def hall_of_fame_history_mouse_actions
      return [nil, nil] unless hall_of_fame_history_navigation_active?

      [
        (can_show_previous_hall_of_fame_history_victory? ? :show_previous_hall_of_fame_history_victory : nil),
        (can_show_next_hall_of_fame_history_victory? ? :show_next_hall_of_fame_history_victory : nil)
      ]
    end

    def show_previous_hall_of_fame_history_victory
      return unless can_show_previous_hall_of_fame_history_victory?

      @hall_of_fame_history_index -= 1
      apply_current_hall_of_fame_history_victory
    end

    def show_next_hall_of_fame_history_victory
      return unless can_show_next_hall_of_fame_history_victory?

      @hall_of_fame_history_index += 1
      apply_current_hall_of_fame_history_victory
    end

    def can_show_previous_hall_of_fame_history_victory?
      hall_of_fame_history_navigation_active? && @hall_of_fame_history_index.positive?
    end

    def can_show_next_hall_of_fame_history_victory?
      hall_of_fame_history_navigation_active? && @hall_of_fame_history_index < (@hall_of_fame_history_victories.size - 1)
    end

    def hall_of_fame_history_navigation_active?
      hall_of_fame_history_navigation_mode? && @animation_state.to_i == 3 && @hall_of_fame_history_victories&.size.to_i > 0
    end

    def current_hall_of_fame_history_victory
      @hall_of_fame_history_victories&.dig(@hall_of_fame_history_index)
    end

    def dispose_hall_of_fame_history_controls
      dispose_hall_of_fame_object(@hall_of_fame_history_bar)
      @hall_of_fame_history_bar = nil

      @hall_of_fame_history_buttons&.each { |button| dispose_hall_of_fame_object(button) }
      @hall_of_fame_history_buttons = nil

      dispose_hall_of_fame_object(@hall_of_fame_history_counter)
      @hall_of_fame_history_counter = nil
    end

    def dispose_hall_of_fame_object(object)
      return unless object

      if object.respond_to?(:disposed?)
        object.dispose unless object.disposed?
      else
        object.dispose
      end
    end
  end
end

module UI
  module Hall_of_Fame
    class History_Control_Button < UI::GenericBase::ControlButton
      private

      def text_rect
        return [14, 3, 62, 13]
      end
    end
  end
end
