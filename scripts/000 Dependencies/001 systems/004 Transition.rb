module UI
  module Message
    # Module defining how the message transition to the screen
    module Transition
      # @return [Yuki::Animation::SignalWaiter]
      def create_pre_line_transition_animation
        return Yuki::Animation.wait_signal do
          if interacting? || Input.press?(:B)
            play_decision_se
            self.pause = false
          end
          next !pause
        end
      end
    end
  end
end