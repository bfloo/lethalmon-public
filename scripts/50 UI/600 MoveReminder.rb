module GamePlay
  # Move reminder Scene
  class Move_Reminder < BaseCleanUpdate::FrameBalanced
    remove_const :HELP_TEXT
    HELP_TEXT = [:ext_text, 100024, 0]
  end
end

