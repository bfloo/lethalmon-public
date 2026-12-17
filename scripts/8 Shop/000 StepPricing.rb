# Shared pricing module for step purchases.
# Provides the quadratic cost formula used by both the Interpreter and the UI.
module StepPricing
  PRICE_BASE = 50
  CURVATURE = 1.5
  INTERMEDIATE_PROGRESSION = 20

  module_function

  # Calculate the total cost of purchasing new steps given the number already purchased.
  # @param already_purchased [Integer] number of steps already purchased
  # @param new_steps [Integer] number of steps to purchase
  # @return [Integer] total cost
  def calculate_cost(already_purchased, new_steps)
    return 0 if new_steps <= 0

    return (already_purchased...(already_purchased + new_steps)).sum do |pos|
      next (PRICE_BASE + CURVATURE * pos**2 + INTERMEDIATE_PROGRESSION * pos).round
    end
  end
end
