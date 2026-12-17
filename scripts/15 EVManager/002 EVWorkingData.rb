module UI
  module EVManager
    # Manages working EV copies for all party Pokemon with constraint logic
    class EVWorkingData
      # @param party [Array<PFM::Pokemon>] the party array
      def initialize(party)
        @party = party
        @max_stat_ev = Configs.stats.max_stat_ev
        @max_total_ev = Configs.stats.max_total_ev
        @all_working_evs = {}
        init_working_copies
      end

      # Switch to a different Pokemon's working copy
      # @param index [Integer] party index
      def select(index)
        @current_index = index
        @working_evs = @all_working_evs[index] || {}
      end

      # Get the current EV value for a stat
      # @param stat_index [Integer]
      # @return [Integer]
      def ev_for(stat_index)
        return @working_evs[STAT_KEYS[stat_index]] || 0
      end

      # Assign a stat's EV to a specific value (with constraints)
      # @param stat_index [Integer]
      # @param value [Integer] target EV value
      # @return [Boolean] true if the value changed
      def assign_ev(stat_index, value)
        key = STAT_KEYS[stat_index]
        current = @working_evs[key]
        remaining = @max_total_ev - working_total + current
        max_allowed = [@max_stat_ev, remaining].min
        new_value = value.clamp(0, max_allowed)
        return false if new_value == current

        @working_evs[key] = new_value
        return true
      end

      # @return [Integer] sum of all working EVs for current Pokemon
      def working_total
        return STAT_KEYS.sum { |key| next @working_evs[key] }
      end

      # @return [Integer]
      attr_reader :max_total_ev

      # Apply all working copies to actual Pokemon objects
      def apply_all
        @all_working_evs.each do |index, evs|
          pokemon = @party[index]
          next unless pokemon

          hp_rate = pokemon.hp.to_f / [pokemon.max_hp, 1].max
          STAT_KEYS.each_with_index do |key, stat_idx|
            pokemon.instance_variable_set(STAT_IVARS[stat_idx], evs[key])
          end
          new_hp = (hp_rate * pokemon.max_hp).round
          pokemon.hp = [new_hp, pokemon.max_hp].min
          pokemon.instance_variable_set(:@hp_rate, pokemon.hp.to_f / [pokemon.max_hp, 1].max)
        end
      end

      # Compute the total EV increase across all Pokemon (decreases are free)
      # @return [Integer] sum of positive (working - original) for every stat of every Pokemon
      def total_delta
        result = 0
        @all_working_evs.each do |index, evs|
          pokemon = @party[index]
          next unless pokemon

          STAT_KEYS.each_with_index do |key, stat_idx|
            original = pokemon.instance_variable_get(STAT_IVARS[stat_idx])
            diff = evs[key] - original
            result += diff if diff > 0
          end
        end

        return result
      end

      # Check if any changes were made compared to original values
      # @return [Boolean]
      def modified?
        @all_working_evs.each do |index, evs|
          pokemon = @party[index]
          next unless pokemon

          STAT_KEYS.each_with_index do |key, stat_idx|
            original = pokemon.instance_variable_get(STAT_IVARS[stat_idx])
            return true if original != evs[key]
          end
        end

        return false
      end

      private

      def init_working_copies
        @party.each_with_index do |pokemon, index|
          next unless pokemon

          @all_working_evs[index] = {}
          STAT_KEYS.each_with_index do |key, stat_idx|
            @all_working_evs[index][key] = pokemon.instance_variable_get(STAT_IVARS[stat_idx])
          end
        end

        @working_evs = @all_working_evs[0] || {}
        @current_index = 0
      end
    end
  end
end
