module BattleUI
  class ExpDistribution
    module FastExpAnimation
      private

      def create_exp_animation_for(pokemon, exp)
        original = pokemon.original
        return nil if exp <= 0 || original.max_level == original.level

        target_exp = original.exp + exp
        next_exp_value = original.exp_lvl.clamp(0, target_exp)
        @exp_data[pokemon] -= next_exp_value - original.exp

        original_exp = original.exp
        original.exp = next_exp_value

        time_to_process = 0.3

        animation = Yuki::Animation.discreet(time_to_process, original, :exp=, original_exp, next_exp_value)
        return [animation, original.exp == original.exp_lvl ? pokemon : nil]
      end
    end

    prepend FastExpAnimation
  end
end