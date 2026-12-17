module Battle
  module Effects
    class Status
      class Burn < Status
        private

        # Return the Burn effect on HP of the Pokemon
        # @return [Integer] number of HP loosen
        def burn_effect
          return (target.max_hp / 16).clamp(1, Float::INFINITY)
        end
      end
    end
  end
end
