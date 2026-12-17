module PFM
  class Wild_Battle
    # Configure the creature array for later selection
    # @param creatures [Array<PFM::Pokemon>]
    # @return [Array<Array(PFM::Pokemon, Float)>] all creatures with their rate to get selected
    def configure_creature(creatures)
      log_error("config creature")
      main_creature = $actors[0]
      ability = creature_ability

      return creatures.map do |creature|
        rate = 1
        rate = send(CHANGE_POKEMON_CHANCE[ability], creature, main_creature) if respond_to?(CHANGE_POKEMON_CHANCE[ability] || :__undef__, true)
        # Cleanse tag (et avant y'avais aussi Repousse)
        if creature.level < main_creature.level
          rate *= 0.33 if main_creature.item_db_symbol == :cleanse_tag
        end
        next [creature, rate]
      end
    end
    # Select the creatures that will be in the battle
    # @param group [Studio::Group] the descriptor of the Wild group
    # @param creature_to_select [Array<Array(PFM::Pokemon, Float)>] list of Pokemon to select with their rates
    # @return [Array<PFM::Pokemon>]
    def select_creature(group, creature_to_select)
      log_error("select_creature")
      main_creature = $actors[0]

      real_rareness = creature_to_select.map.with_index do |(creature, rate), index|
        encounter = group.encounters[index % group.encounters.size]
        #next [creature, 0] if repel_active? && !fishing_battle? && creature.level < main_creature.level

        next [creature, rate * encounter.encounter_rate]
      end

      # This reducer prevents to select the exact same Creature twice
      reduced_rareness = real_rareness.reduce([]) { |acc, curr| acc << (curr.last + (acc.last || 0)) }
      max_rand = reduced_rareness.last
      return [] unless max_rand&.positive?

      is_double_battle = group.is_double_battle || $game_variables[Yuki::Var::Allied_Trainer_ID] > 0
      return (is_double_battle ? 2 : 1).times.reduce([]) do |acc, _|
        # Tirage flottant : les taux peuvent être fractionnaires (Regard Vif/Intimidation 0.5, Rune Purifiante 0.33).
        # Avec rand(max_rand.to_i), un total < 1 donnait rand(0) => ArgumentError "invalid argument - 0"
        nb = Random::WILD_BATTLE.rand(max_rand.to_f)
        index = reduced_rareness.find_index { |i| i > nb } || real_rareness.size - 1
        creature = real_rareness[index].first
        redo if acc.include?(creature)
        acc << creature
      end
    end
    # Test if a remaining battle is available
    # @return [Boolean]
    def remaining_battle_available?
      log_error("remaining_battle")
      system_tag = game_state.game_player.system_tag_db_symbol
      terrain_tag = game_state.game_player.terrain_tag
      current_group = @groups.find { |group| group.tool.nil? && group.system_tag == system_tag && group.terrain_tag == terrain_tag }
      return false unless current_group

      actor_level = $actors[0].level
      #if PFM.game_state.repel_count > 0 && current_group.encounters.all? { |encounter| encounter.level_setup.repel_rejected(actor_level) }
      #  return false
      #end


      return true
    end
    # Compute the encounter count factor
    # @return [Float, Integer]
    def encounter_count_factor
      ability_db_symbol = $actors[0]&.ability_db_symbol || :__undef__

      return 0.5 if repel_active?
      if ENCOUNTER_FREQ_INCREASE.key?(ability_db_symbol)
        return 0.5 unless ENCOUNTER_FREQ_INCREASE[ability_db_symbol]
        return 0.5 if ENCOUNTER_FREQ_INCREASE[ability_db_symbol].call
      elsif ENCOUNTER_FREQ_DECREASE.key?(ability_db_symbol)
        return 2 unless ENCOUNTER_FREQ_DECREASE[ability_db_symbol]
        return 2 if ENCOUNTER_FREQ_DECREASE[ability_db_symbol].call
      end

      return 1
    end
  end
end