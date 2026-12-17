class Interpreter
  # Upgrades the shop by adding new items and handling purchase logic for special items.
  #
  # - Initializes the `@already_bought` hash to track if the `:talus_jumper` item has been purchased.
  # - If the player has not already bought `:talus_jumper` and possesses it in their bag, adds `:void_jump` to the
  #   limited shop,
  #   displays a message, and marks `:talus_jumper` as bought.
  # - Initializes the `@shop_items` hash with available shop items and their prices.
  # - Adds `:ticket_seconde_chance` to the shop if not in easy mode.
  # - Opens the shop interface with the current shop items and a background.
  #
  # @return [void]
  def upgrade_shop
    @already_bought ||= { talus_jumper: false }

    unless @already_bought[:talus_jumper] || !$bag.has_item?(:talus_jumper)
      add_items_to_limited_shop(:shop_upgrade, [:void_jump], [1])
      message(ext_text(23, 109))
      @already_bought[:talus_jumper] = true
    end

    @shop_items ||= { canne: 750, ticket_planete: 3000, talus_jumper: 2000, void_jump: 5000, premium_boots: 6000, extension_dexplo: 5000}

    @shop_items[:ticket_seconde_chance] = 5000 unless easy_mode?
    @shop_items[:ticket_retour] = 3000
    @shop_items[:replay_pass] = 2000 unless $game_switches[134]
    @shop_items[:t_retour_infini] = 100000 if $game_switches[280]
    @shop_items[:t_planete_infini] = 100000 if $game_switches[280]

    open_shop(:shop_upgrade, @shop_items, show_background: true)
  end

  # Determines if the game is currently set to easy mode.
  # Returns true if the difficulty variable is set to 0, indicating easy mode.
  #
  # @return [Boolean] true if easy mode is active, false otherwise
  def easy_mode?
    ($game_variables[Yuki::Var::ChoixDifficulty]).zero?
  end

  # Calculates the total cost for purchasing a specified number of steps in the shop upgrade system.
  #
  # The cost for each step increases exponentially based on a predefined factor.
  # - The base price for the first step is 50.
  # - The price for each subsequent step is calculated as: price_base * (factor ** step_position).
  # - The factor is set so that the 100th step costs approximately 20,000.
  #
  # Game variables used:
  # - $game_variables[967]: Number of steps already purchased.
  # - $game_variables[966]: Number of steps the player wants to purchase.
  # - $game_variables[965]: Variable where the total calculated cost is stored.
  #
  # No parameters.
  # No return value; updates $game_variables[965] with the total cost.
  def calculate_cost_of_steps
    $game_variables[965] = StepPricing.calculate_cost($game_variables[967], $game_variables[966])
  end

  # Refill du shop d'Edouard après une arène (common event 67 "After Gym Leader").
  # Ne se fait qu'une fois, à partir du 3e badge.
  def refill_upgrade_shop_after_gym
    return if $game_switches[Yuki::Sw::UPGRADE_SHOP_REFILLED]
    return if $game_variables[Yuki::Var::Badge_Count] < 3

    discovery = $game_switches[Yuki::Sw::DISCOVERY_MODE]
    shop = PFM.game_state.shop
    shop.refill_limited_shop(:shop_upgrade, [:replay_pass], [1]) unless discovery
    shop.refill_limited_shop(:shop_upgrade, [:ticket_seconde_chance], [1]) unless discovery || easy_mode?
    shop.refill_limited_shop(:shop_upgrade, [:ticket_retour, :ticket_planete], [1, 1])
    $game_switches[Yuki::Sw::UPGRADE_SHOP_REFILLED] = true
  end

  def got_every_upgrade?
    # Le joueur a le talus_jumper mais pas encore le void_jump = il faut rouvrir
    return false if $bag.has_item?(:talus_jumper) && !$bag.has_item?(:void_jump)

    return true if PFM.game_state.shop.shop_list[:shop_upgrade].empty?

    return false
  end

end
