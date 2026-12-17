module UI
  module IVManager
    # Manages working IV copies for all party Pokemon with constraint logic
    class IVWorkingData
      # @param party [Array<PFM::Pokemon>] the party array
      def initialize(party)
        @party = party
        @all_working_ivs = {}
        init_working_copies
      end

      # Switch to a different Pokemon's working copy
      # @param index [Integer] party index
      def select(index)
        @current_index = index
        @working_ivs = @all_working_ivs[index] || {}
      end

      # Get the current IV value for a stat
      # @param stat_index [Integer]
      # @return [Integer]
      def iv_for(stat_index)
        return @working_ivs[STAT_KEYS[stat_index]] || 0
      end

      # Assign a stat's IV to a specific value (clamped to 0..IV_MAX, no total cap)
      # @param stat_index [Integer]
      # @param value [Integer] target IV value
      # @return [Boolean] true if the value changed
      def assign_iv(stat_index, value)
        key = STAT_KEYS[stat_index]
        current = @working_ivs[key]
        new_value = value.clamp(0, IV_MAX)
        return false if new_value == current

        @working_ivs[key] = new_value
        return true
      end

      # @return [Integer] sum of all working IVs for current Pokemon (display only, no cap)
      def working_total
        return STAT_KEYS.sum { |key| next @working_ivs[key] }
      end

      # Apply all working copies to actual Pokemon objects
      def apply_all
        @all_working_ivs.each do |index, ivs|
          pokemon = @party[index]
          next unless pokemon

          hp_rate = pokemon.hp.to_f / [pokemon.max_hp, 1].max
          STAT_KEYS.each_with_index do |key, stat_idx|
            pokemon.instance_variable_set(STAT_IVARS[stat_idx], ivs[key])
          end
          new_hp = (hp_rate * pokemon.max_hp).round
          pokemon.hp = [new_hp, pokemon.max_hp].min
          pokemon.instance_variable_set(:@hp_rate, pokemon.hp.to_f / [pokemon.max_hp, 1].max)
        end
      end

      # Compute the total cost across all Pokemon:
      # cost = sum of abs(working_iv - original_iv) / IV_RANGE * PRICE_PER_IV_RANGE
      # Both increases and decreases are charged.
      # @return [Integer]
      def total_cost
        result = 0
        @all_working_ivs.each do |index, ivs|
          pokemon = @party[index]
          next unless pokemon

          STAT_KEYS.each_with_index do |key, stat_idx|
            original = pokemon.instance_variable_get(STAT_IVARS[stat_idx])
            diff = (ivs[key] - original).abs
            result += diff * IV_COST  # 50$ par IV modifié
          end
        end

        return result
      end

      # Check if any changes were made compared to original values
      # @return [Boolean]
      def modified?
        @all_working_ivs.each do |index, ivs|
          pokemon = @party[index]
          next unless pokemon

          STAT_KEYS.each_with_index do |key, stat_idx|
            original = pokemon.instance_variable_get(STAT_IVARS[stat_idx])
            return true if original != ivs[key]
          end
        end

        return false
      end

      private

      def init_working_copies
        @party.each_with_index do |pokemon, index|
          next unless pokemon

          @all_working_ivs[index] = {}
          STAT_KEYS.each_with_index do |key, stat_idx|
            @all_working_ivs[index][key] = pokemon.instance_variable_get(STAT_IVARS[stat_idx])
          end
        end

        @working_ivs = @all_working_ivs[0] || {}
        @current_index = 0
      end
    end
  end
end