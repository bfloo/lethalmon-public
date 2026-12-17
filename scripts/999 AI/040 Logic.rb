module Battle
  class Logic
    # Tell if the AI is currently previewing a move's outcome (no real side effect should happen)
    # @return [Boolean, nil]
    attr_accessor :simulating_move_choice
  end
end
