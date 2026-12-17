# Adds the running choice to your options
# Make sure you edit your text files, default is file 100042.
# Made by Invatorzen
module GamePlay
  class Options < BaseCleanUpdate::FrameBalanced
    PREDEFINED_OPTIONS[:auto_save] = [:auto_save, :choice, [true, false], [[:ext_text, 24, 23], [:ext_text, 24, 24]], [:text_get, 42, 68], [:text_get, 42, 69], :auto_save]
  end
end

# Initializes the option to true
# Change @toggled_running_choice to false if you want it off by default
# Made by Invatorzen
module PFM
  class Options
		attr_accessor :auto_save
	  alias auto_save_initialize initialize
	  def initialize(starting_language, game_state = PFM.game_state)
			auto_save_initialize(starting_language, game_state = PFM.game_state)
			@auto_save = false #Default option
	  end
  end
end
