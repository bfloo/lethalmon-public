# Initializes the option to true
# Change @toggled_running_choice to false if you want it off by default
# Made by Invatorzen

module PFM
  class Options
    attr_accessor :toggled_manually_pc
	  alias toggled_manually_pc_initialize initialize
	  def initialize(starting_language, game_state = PFM.game_state)
	    toggled_manually_pc_initialize(starting_language, game_state = PFM.game_state)
	    @toggled_manually_pc = true #Default option
	  end
  end
end