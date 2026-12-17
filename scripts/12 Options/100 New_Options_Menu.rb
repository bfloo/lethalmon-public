# Adds the running choice to your options
# Make sure you edit your text files, default is file 100042.
# Made by Invatorzen
module GamePlay
  class Options < BaseCleanUpdate::FrameBalanced
    # Adds new options	
    PREDEFINED_OPTIONS[:toggled_manually_pc] = [:toggled_manually_pc, :choice, [true, false], [[:ext_text, 24, 18], [:ext_text, 24, 19]], [:ext_text, 24, 20], [:ext_text, 24, 21], :toggled_manually_pc]  end
end