module PFM
  module ChooseStarter
    module_function

    # Randomly selects one starter from each type: grass, fire, and water.
    #
    # @return [Array<Symbol>] an array with three elements: one grass, one fire, and one water starter
    def randomize_starters
      return [
        META[:STARTERS][:grass].sample,
        META[:STARTERS][:fire].sample,
        META[:STARTERS][:water].sample
      ]
    end

    # Randomly selects a specified number of starter elements from the combined list of all starters.
    #
    # @param count [Integer] the number of starters to select (default: 3)
    # @return [Array<Symbol>] an array containing the randomly selected starters
    def randomize_all(count = 3)
      all_starters = META[:STARTERS].values.flatten
      return (all_starters + META[:STARTER_ALL]).sample(count)
    end
  end
end

# Backward compatibility alias for event scripts
Randomize = PFM::ChooseStarter
