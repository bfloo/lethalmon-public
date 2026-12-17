module Battle
  class Logic
    # Class responsive of calculating experience & EV of Pokemon when a Pokemon faints
    class ExpHandler
      # Distribute the experience for a single pokemon
      # @param enemy [PFM::PokemonBattler]
      # @return [Hash{ PFM::PokemonBattler => Integer }]
      def distribute_exp_for(enemy)
        return {} if logic.battle_info.disallow_exp?

        pokemons = pokemons_eligible(enemy)

        distribute_ev_to(pokemons, enemy)
        exp_data = distribute_global_exp_for(pokemons, enemy)

        enemy.exp_distributed = true

        return exp_data.to_h
      end

      private

      # Get the list of Pokemon that should receive the EV/EXP
      # @param enemy [PFM::PokemonBattler]
      # @return [Array<PFM::PokemonBattler>]
      def pokemons_eligible(enemy)
        return logic.trainer_battlers.select do |receiver|
          next false if receiver.dead?
          next false if receiver.max_level == receiver.level
          next true
        end
      end

      # Exp distribution formula when multi-exp is in bag (thus act as global distribution)
      # @param enemy [PFM::PokemonBattler]
      # @param expable [Array<PFM::PokemonBattler>]
      # @return [Array<[PFM::PokemonBattler, Integer]>]
      def distribute_global_exp_for(expable, enemy)
        return expable.map do |receiver|
          exp = exp_calculation(receiver, enemy).floor

          receiver.delete_battler_to_encounter_list(enemy) if receiver.encountered?(enemy)

          next [receiver, exp]
        end
      end

      # Calculation formula for earned EXP value
      # @param receiver [PFM::PokemonBattler]
      # @param enemy [PFM::PokemonBattler]
      def exp_calculation(receiver, enemy)
        a = exp_base(enemy)
        b = trainer_battle_multiplier
        c = fought_multiplier(receiver, enemy)
        d = level_multiplier(enemy.level, receiver.level)
        e = exp_multipliers(receiver)

        return (a * b * c * d + 1) * e
      end

      # Base EXP
      # @param enemy [PFM::PokemonBattler]
      # @return [Float]
      def exp_base(enemy)
        return enemy.base_exp * enemy.level / 5
      end

      # Multiplier depending on battle was against trainer or not
      # @return [Integer, Float]
      def trainer_battle_multiplier
        return logic.battle_info.trainer_battle? ? 1.5 : 1
      end

      # Multiplier depending on if the pokemon fought or not
      # @param receiver [PFM::PokemonBattler]
      # @param enemy [PFM::PokemonBattler]
      # @return [Integer, Float]
      def fought_multiplier(receiver, enemy)
        return 1 if receiver.can_fight?
        return 0.5 if receiver.encountered?(enemy)

        return 0.5 # 0.25 Avant 
      end

      # Multiplier depending on levels of enemy and receiver
      # @param enemy_level [Integer]
      # @param receiver_level [Integer]
      # @return [Float]
      def level_multiplier(enemy_level, receiver_level)
        a = Math.sqrt(2.0 * enemy_level + 10)
        b = (2.0 * enemy_level + 10)**2

        c = Math.sqrt(enemy_level + receiver_level + 10)
        d = (enemy_level + receiver_level + 10)**2

        return (a * b).abs / (c * d).abs
      end

      # Exp multipliers
      # @param receiver [PFM::PokemonBattler]
      def exp_multipliers(receiver)
        lucky_factor = receiver.hold_item?(:lucky_egg) ? 1.5 : 1
        trade_factor = receiver.from_player? ? 1 : 1.5
        multitude_factor = 2.0 # Pour x2 le gain d'xp

        return lucky_factor * trade_factor * multitude_factor
      end
    end
  end
end
