module Gyms
  module_function

  # Initializes the gym IDs in the global state.
  # Copies the gym metadata from META[:GYM_IDS] into $lethalmon_state[:gym_ids].
  #
  # @note Each gym is duplicated, a plain Array#dup would share the hashes with META
  #   and set_faced would mutate the constant for the whole process
  # @return [void]
  def init_gyms
    $lethalmon_state[:gym_ids] = META[:GYM_IDS].map(&:dup)
  end

  # Retrieves a gym object from the global state by its unique ID.
  #
  # @param id [Integer, String] The unique identifier of the gym to find.
  # @return [Hash, nil] The gym hash if found, or nil if no gym with the given ID exists.
  def get_by_id(id)
    $lethalmon_state[:gym_ids].find { |g| g[:id] == id }
  end

  # Retrieves a gym object from the global state by its type symbol.
  #
  # @param type_symbol [Symbol] The type symbol of the gym to find.
  # @return [Hash, nil] The gym hash if found, otherwise nil.
  def get_by_type_symbol(type_symbol)
    $lethalmon_state[:gym_ids].find { |g| g[:type_symbol] == type_symbol }
  end

  # Get the type symbols that have a gym
  # @return [Array<Symbol>] the type symbol of every gym of META
  def gym_types
    META[:GYM_IDS].map { |g| g[:type_symbol] }
  end

  # Get a random gym among the gyms still in the pool
  # @note A gym leaves the pool when the player was sent to it or when the bonus TM
  #   shop granted its type
  # @return [Hash, nil] the gym hash, nil if no gym is left
  def random_unfaced_gym
    gyms = available_gyms
    return nil if gyms.empty?

    gyms.sample
  end

  # Get every gym still in the pool, neither faced nor unlocked by the bonus TM shop
  # @return [Array<Hash>] the list of available gyms
  def available_gyms
    return [] unless $lethalmon_state[:gym_ids].is_a?(Array)

    $lethalmon_state[:gym_ids].reject { |g| g[:faced] || g[:tm_unlocked] }
  end

  # Get the type symbols the bonus TM shop can still grant from the gym pool
  # @note A type already won in a gym is never granted, whatever its :faced flag says
  # @return [Array<Symbol>] the type symbols of the gyms the player may still face
  def types_available_for_tm_bonus
    won_types = $type_won&.list_types || []

    available_gyms.map { |g| g[:type_symbol] } - won_types
  end

  # Take a gym out of the pool because the bonus TM shop granted its type
  # @note The gym is not marked as faced, the player never fought it and :faced is what
  #   tells the game a gym run was left unfinished
  # @param type_symbol [Symbol] the type symbol granted by the bonus TM shop
  # @return [Boolean] if a gym matched that type
  def mark_tm_unlocked(type_symbol)
    return false unless $lethalmon_state[:gym_ids].is_a?(Array)

    gym = get_by_type_symbol(type_symbol)
    return false unless gym

    gym[:tm_unlocked] = true
    true
  end

  # Checks if the player has faced a specific gym.
  #
  # @param gym_id [Integer] The unique identifier of the gym to check.
  # @return [Boolean] Returns true if the gym has been faced, false otherwise.
  def faced_gym?(gym_id)
    gym = $lethalmon_state[:gym_ids].find { |g| g[:id] == gym_id }
    return false unless gym

    gym[:faced]
  end

  # Sets the price for the "strange man" based on the current index stored in $game_variables[988].
  # The price is selected from the price_info array ([500, 1000, 1500]) and assigned to $game_variables[938].
  #
  # @return [void]
  def setup_strange_man
    price_info = [500, 1000, 1500, 2000, 2500, 3000, 5000]

    $game_variables[938] = price_info[$game_variables[988]]
  end

  # Predicts a random gym for the "strange man" event.
  # Selects a random gym that has not been faced yet, stores its ID in a game variable,
  # marks the gym as faced, sets a text variable for the gym type, and displays a message.
  #
  # Side Effects:
  # - Updates $game_variables[Yuki::Var::PredictedGym] with the selected gym's ID.
  # - Calls set_faced(true) to mark the gym as faced.
  # - Sets the "[TYPE]" variable in PFM::Text for message display.
  # - Displays a message to the player using $scene.display_message.
  #
  # No parameters.
  # No return value.
  def predict_random_gym_for_strange_man
    random = random_unfaced_gym
    return log_error('Aucune arène disponible pour la prédiction de l\'homme étrange.') unless random

    $game_variables[279] += 1 # Nombre d'utilisation
    $game_switches[931] = true
    $game_variables[Yuki::Var::PredictedGym] = random[:id]
    set_faced(true)
    PFM::Text.set_variable("[TYPE]", ext_text(30, random[:type_id]))
    $scene.display_message(ext_text(53, 6))
  end

  # Sets the 'faced' status for the current gym based on the provided status.
  #
  # @param status [Boolean] The status to set for the 'faced' attribute.
  #   Typically indicates whether the gym has been faced or not.
  # @return [void]
  #   Returns nothing. If the gym is not found, no action is taken.
  def set_faced(status)
    gym = $lethalmon_state[:gym_ids].find { |g| g[:id] == ($game_switches[931] ? $game_variables[114] : $game_variables[999]) }
    return unless gym

    gym[:faced] = status
  end

  # Resets the prediction state related to the "strange man" event.
  # This method performs the following actions:
  # - Sets game switches 983 and 930 to false.
  # - Resets self switches 'A' and 'B' for the event at map coordinates (55, 24).
  # - If game switch 931 is true, sets it to false and resets the predicted gym variable to 0.
  #
  # No parameters.
  # No return value.
  def reset_gym_prediction
    $game_switches[983] = false # Lost and Comeback
    $game_switches[930] = false # Homme Etrange Présent
    Interpreter.new.set_self_switch(false, 'A', 55, 24)
    Interpreter.new.set_self_switch(false, 'B', 55, 24)
    Interpreter.new.set_self_switch(false, 'C', 55, 24)

    return unless $game_switches[931]

    $game_switches[931] = false
    $game_variables[Yuki::Var::PredictedGym] = 0
  end

  # Rebuild the gym list from META while keeping the runtime keys of the save
  # @note Any key added to META reaches existing saves on the next map init, and a
  #   runtime key missing from the save falls back to its META default
  # @return [void]
  def synchronize
    current_gyms = $lethalmon_state[:gym_ids]
    current_by_id = current_gyms.index_by { |g| g[:id] }

    $lethalmon_state[:gym_ids] = META[:GYM_IDS].map do |meta|
      existing = current_by_id[meta[:id]]
      next meta.dup unless existing

      meta.merge(existing.slice(*RUNTIME_KEYS))
    end

    sync_tm_unlocked
  end

  # Apply the invariant "a type granted by the bonus TM shop takes its gym out of the
  # pool, without ever marking it faced"
  # @note A gym can never be both faced and unlocked by the bonus TM shop, the bonus
  #   draw skips the gyms already faced
  # @note Applying it on every synchronize is what makes the older saves consistent, it
  #   takes out the gyms of the types granted before the bonus could reach the gym pool
  #   and clears the :faced flag the old flying specific fix used to set, which inflated
  #   the faced count and could trigger a wrong LOST_AND_COMEBACK
  # @return [void]
  def sync_tm_unlocked
    got_types = $type_got&.list_types
    return if got_types.nil? || got_types.empty?

    won_types = $type_won&.list_types || []
    $lethalmon_state[:gym_ids].each do |gym|
      next unless got_types.include?(gym[:type_symbol])

      gym[:tm_unlocked] = true
      gym[:faced] = false unless won_types.include?(gym[:type_symbol])
    end
  end
end
