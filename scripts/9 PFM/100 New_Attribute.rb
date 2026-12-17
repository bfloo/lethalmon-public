module PFM
  class Pokemon
    attr_reader :captured_as
    attr_accessor :sold
    attr_writer :revived_from_fossil
    # Return the db_symbol of the Pokemon when captured
    # @return [Symbol]
    def captured_as
      return @captured_as ||= db_symbol
    end
    # Return the if the Pokémon has been sold yet
    # @return [Boolean]
    def sold
      return @sold ||= false
    end
    # Return if the Pokémon comes from a fossil revival (sold at PriceCreatures::FOSSIL_PRICE)
    # Pokémon from saves made before this attribute existed don't have the variable and read as false
    # @return [Boolean]
    def revived_from_fossil?
      return @revived_from_fossil == true
    end
    private
    
    # Method assigning the ID, level, shiny property
    # @param id [Integer, Symbol] ID of the Pokemon in the database
    # @param level [Integer] level of the Pokemon
    # @param force_shiny [Boolean] if the Pokemon have 100% chance to be shiny
    # @param no_shiny [Boolean] if the Pokemon have 0% chance to be shiny (override force_shiny)
    def primary_data_initialize(id, level, force_shiny, no_shiny)
      real_id = id.is_a?(Symbol) ? data_creature(id).id : id.to_i
      @id = real_id
      @db_symbol = data_creature(real_id).db_symbol
      code_initialize
      self.shiny = force_shiny if force_shiny
      self.shiny = !no_shiny if no_shiny
      @level = level.clamp(1, Float::INFINITY)
      @step_remaining = 0
      @ribbons = []
      # @type [Array<PFM::Skill>]
      @skill_learnt = []
      # @type [Array<PFM::Skill>]
      @skills_set = []
      @sub_id = nil
      @sub_code = nil
      @sub_form = nil
      @status = 0
      @status_count = 0
      @battle_stage = Array.new(7, 0)
      @position = 0
      @battle_turns = 0
      @mega_evolved = false
      @evolve_var = 0
      @captured_as ||= @db_symbol
      @sold = false
    end
  end
end