# Adds the running choice to your options
# Make sure you edit your text files, default is file 100042.
# Made by Invatorzen
module GamePlay
  class Options < BaseCleanUpdate::FrameBalanced
    # Adds new options	
    PREDEFINED_OPTIONS[:catch_rename] = [:catch_rename, :choice, [true, false], [[:ext_text, 24, 23], [:ext_text, 24, 24]], [:ext_text, 24, 22], [:ext_text, 24, 25], :catch_rename]
  end
end

# Initializes the option to true
# Change @toggled_running_choice to false if you want it off by default
# Made by Invatorzen

module PFM
  class Options
		attr_accessor :toggled_catch_rename
	  alias catch_rename_initialize initialize
	  def initialize(starting_language, game_state = PFM.game_state)
			catch_rename_initialize(starting_language, game_state = PFM.game_state)
			@catch_rename = true #Default option
	  end
  end
end