# Handles Pokéballs that instantly sell the Pokémon they catch instead of storing it in the team/PC.
# See scripts/999 Misc Plugin Fixes/101 Scene Choice.rb for the capture interception.
module CreatureAutoSell
  # db_symbol of every Pokéball that triggers an automatic sale on capture
  BALLS = %i[sell_ball vente_ball_v2].freeze

  module_function

  # Tell if the given ball triggers an automatic sale on capture
  # @param ball [Studio::BallItem, nil]
  # @return [Boolean]
  def ball?(ball)
    return false unless ball

    BALLS.include?(ball.db_symbol)
  end

  # Tell if the creature is exempted from the auto-sale (same rule as the manual PC sale, eg legendaries)
  # @param pkmn [PFM::Pokemon]
  # @return [Boolean]
  def exempted?(pkmn)
    !Interpreter.can_sell_pokemon?(pkmn)
  end

  # Replicate the capture bookkeeping normally performed by PFM::GameState#add_pokemon (Pokedex, capture count),
  # without ever storing the creature in the team/PC
  # @param pkmn [PFM::Pokemon]
  def register_capture(pkmn)
    return if pkmn.egg?

    pokedex = PFM.game_state.pokedex
    pokedex.increase_creature_fought(pkmn.id)
    pokedex.increase_creature_caught_count(pkmn.id)
    pokedex.mark_shiny_caught(pkmn.db_symbol, pkmn.form) if pkmn.shiny?
    $game_variables[Yuki::Var::Caught_Pokemon] += 1
  end

  # Give the creature's held item to the player so it isn't lost during the sale
  # @param pkmn [PFM::Pokemon]
  def collect_held_item(pkmn)
    item = pkmn.item_holding
    return if item == 0

    $bag.add_item(item, 1)
    pkmn.item_holding = 0
  end

  # Sell the creature and credit the player
  # @param pkmn [PFM::Pokemon]
  # @return [Integer] amount of money earned
  def sell(pkmn)
    PriceCreatures.sell_creature(pkmn)
  end
end
