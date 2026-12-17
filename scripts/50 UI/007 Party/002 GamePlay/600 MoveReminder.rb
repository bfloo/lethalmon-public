module GamePlay
  # Move reminder Scene
  class Move_Reminder < BaseCleanUpdate::FrameBalanced
    include MoveReminderMixin
    # Create the generic base used by the Move Reminder UI
    def create_base
      @base = UI::OptionsUI.new(@viewport, BUTTON_TEXTS.collect { |txt| get_text(txt) }, BUTTON_KEYS)
    end
  end
end