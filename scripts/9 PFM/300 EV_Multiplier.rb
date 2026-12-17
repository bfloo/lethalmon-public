module PFM
  class Pokemon

    # Return the EV modifier depending on some conditions
    # @return [Integer] the EV modifier
    def ev_modifier
      n = 2 # instead of 1
      n *= 2 if item_db_symbol == :macho_brace
      n *= 2 if pokerus_affected?
      return n
    end
  end
end