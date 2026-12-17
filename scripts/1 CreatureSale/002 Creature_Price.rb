module PriceCreatures
  module_function

  # Retrieves a collection of creatures that belong to the specified price group
  #
  # @param price [Integer, Float] The price point to search for in the PRICE_GROUPS constant
  # @return [Array] The collection of creatures matching the given price, or an empty array if no match is found
  def get_price_group(price)
    PRICE_GROUPS.find { |group_price, _| group_price == price }&.last || []
  end

  # Returns the price group for a given creature symbol.
  #
  # @param symbol [Symbol] The symbol representing the creature.
  # @return [Object] The price group associated with the creature, or nil if not found.
  def get_creature_price(symbol)
    PRICE_GROUPS.find { |_, creatures| creatures.include?(symbol) }&.first
  end

  # Calculates the sale price of a creature based on its attributes.
  #
  # The price is determined by the base price of the creature (from its db_symbol),
  # and adjusted with bonuses and maluses according to the creature's properties:
  # - Bonus:
  #   - +0.8 if the creature is shiny
  #   - +1.2 if the creature is affected by Pokerus
  #   - +0.01 per level of the creature (not in hardcore mode)
  # - Malus:
  #   - +0.05 if the creature has a status
  #   - +0.08 if the creature is KO
  # A creature revived from a fossil uses FOSSIL_PRICE as base price and gets no level bonus.
  #
  # The final price is calculated as:
  #   price * (1 + bonus - malus)
  # and returned as an integer.
  #
  # @param creature [Object] The creature whose price is to be calculated. Must respond to
  #   :db_symbol, :shiny?, :pokerus_affected?, :level, :status, :dead?, and :revived_from_fossil?.
  # @return [Integer] The calculated price of the creature, or 0 if base price is not found.
  def calculate_creature_price(creature)
    fossil = creature.revived_from_fossil?
    price = fossil ? FOSSIL_PRICE : get_creature_price(creature.db_symbol)
    return 0 unless price

    bonus = 0.0
    bonus += 0.8 if creature.shiny?
    bonus += 1.2 if creature.pokerus_affected?
    bonus += 0.01 * creature.level unless fossil || $game_switches[Yuki::Sw::HARDCORE_MODE]

    malus = 0.0
    malus += 0.05 if creature.status != 0
    malus += 0.08 if creature.dead?

    (price * (1 + bonus - malus)).to_i
  end

  # Calculates and sets the sale price for the selected creature.
  # Retrieves the currently selected creature from the party using a game variable,
  # then sets another game variable to the creature's price, considering if it is shiny.
  # Also updates a text variable with the name of a specific actor for display purposes.
  #
  # Returns nothing if no creature is selected.
  #
  # @return [void]
  def sale_creature
    creature = $actors[$game_variables[Yuki::Var::Party_Menu_Sel]]
    return unless creature

    $game_variables[994] = PriceCreatures.calculate_creature_price(creature)

    PFM::Text.set_variable('[POKE]', $actors[$game_variables[43]].name)
  end

  def sale_creature_in_pc(creature)
    return unless creature

    $game_variables[994] = PriceCreatures.calculate_creature_price(creature)
  end

  # Sell a single creature: credit the player and update every sale-related counter
  # @param creature [PFM::Pokemon]
  # @return [Integer] the amount of money earned
  def sell_creature(creature)
    $game_variables[943] += 1
    Interpreter.sell_poke_increment_honnor

    price = calculate_creature_price(creature)
    PFM.game_state.add_money(price)

    $game_variables[953] += 1 if creature.captured_as != creature.db_symbol && creature.sold != true
    creature.sold = true

    return price
  end
end
