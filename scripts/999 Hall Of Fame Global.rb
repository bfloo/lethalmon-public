module GamePlay
  class Save
    module SaveHallOfFameGlobal
      # Saves the game including the global Hall of Fame data.
      # @param filename [String, nil] name of the save file (nil = auto-generate name)
      # @param no_file [Boolean] if true, the save is returned but not written to a file
      def save(filename = nil, no_file = false)
        GlobalHallOfFame.update_global_hall_of_fame_info

        super
      end
    end

    class << self
      prepend SaveHallOfFameGlobal
    end
  end
end
