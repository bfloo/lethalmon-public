# Adds the running choice to your options
# Make sure you edit your text files, default is file 100042.
# Made by Invatorzen
module GamePlay
  class Options < BaseCleanUpdate::FrameBalanced
    # Adds new options	
    PREDEFINED_OPTIONS[:keyboard_binding] = [:keyboard_binding, :choice, [true, false], [[:ext_text, 49, 72], [:ext_text, 49, 73]], [:ext_text, 49, 71], [:ext_text, 49, 74], :keyboard_binding]
  end
end

# Initializes the option to true
# Change @toggled_running_choice to false if you want it off by default
# Made by Invatorzen

module PFM
  class Options
    attr_accessor :keyboard_binding 

    alias keyboard_binding_initialize initialize
    def initialize(starting_language, game_state = PFM.game_state)
      keyboard_binding_initialize(starting_language, game_state)
      @keyboard_binding = true
    end
  end
end