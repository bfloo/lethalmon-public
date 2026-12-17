module PFM
  class Pokemon
    module ForcedTransformations
      # Force this Pokémon straight to an explicit form, bypassing form=/form_calibrate entirely.
      # @note Several species carry a FORM_CALIBRATE hook that silently recalculates the form from
      #   unrelated state (HP%, held item...) on every call — ex: Zygarde's 50%/100% switch only
      #   applies with reason :battle and hp_rate <= 0.5, and this project's non-vanilla Primal form
      #   indices don't match the hook's assumptions either. This skips that hook so a scripted,
      #   deterministic form change (ex: a boss reaching a specific HP bar) actually sticks.
      # @param form [Integer]
      # @param ability_symbol [Symbol, Integer, nil] new ability; re-derived from the form's own
      #   ability list via #update_ability when omitted
      def force_form!(form, ability_symbol = nil)
        return unless data_creature(db_symbol).forms.any? { |creature_form| creature_form.form == form }

        @character = nil
        @form = form
        ability_symbol ? force_ability!(ability_symbol) : update_ability
      end

      # Force this Pokémon's ability directly, bypassing the temporary battle-only override
      # PokemonBattler#ability= otherwise writes to (so it actually sticks instead of being masked
      # by whatever the battler's ability was overridden to earlier in the fight).
      # @param ability_symbol [Symbol, Integer]
      def force_ability!(ability_symbol)
        @ability = data_ability(ability_symbol).id
        self.ability = nil if is_a?(PFM::PokemonBattler)
      end

      # Force this Pokémon to Mega Evolve into its first available Mega form, regardless of held
      # item. Mirrors #mega_evolve exactly (form + ability reroll), just skipping the "holds the
      # right Mega Stone" gate #can_mega_evolve? enforces.
      # @return [Integer, false] the Mega form reached, or false if this species has no Mega Evolution
      def force_mega_evolve!
        return false if mega_evolved?

        mega_evolution = data.evolutions.find { |evolution| evolution.condition_data(:gemme) }
        return false unless mega_evolution

        @mega_evolved = @form
        @form = mega_evolution.form
        force_ability!(data.abilities.sample)
        return @form
      end
    end

    prepend ForcedTransformations
  end
end
