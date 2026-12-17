module Battle
  module Effects
    # A Bind that never wears off on its own (no turn counter) and keeps trapping and damaging its
    # target even once its origin has fainted or left the field, at Binding Band strength (1/6 max
    # HP per turn) regardless of what the origin actually holds. Built for scripted "the boss won't
    # let you flee this fight" effects, where the origin (ex: a boss on its last bar) may die moments
    # after inflicting it. Only Rapid Spin/Defog (still honored, see #rapid_spin_affected?), the
    # target fainting, or the battle ending can end it.
    class PersistentBind < Bind
      # Function called at the end of a turn
      # @param logic [Battle::Logic] logic of the battle
      # @param scene [Battle::Scene] battle scene
      # @param battlers [Array<PFM::PokemonBattler>] all alive battlers
      def on_end_turn_event(logic, scene, battlers)
        return if @pokemon.dead?
        return if @pokemon.has_ability?(:magic_guard)

        scene.display_message(message)
        logic.damage_handler.damage_change((@pokemon.max_hp / hp_factor).clamp(1, Float::INFINITY), @pokemon)
      end

      # Function called when testing if pokemon can switch (when he couldn't passthrough)
      # @param handler [Battle::Logic::SwitchHandler]
      # @param pokemon [PFM::PokemonBattler]
      # @param skill [Battle::Move, nil] potential skill used to switch
      # @param reason [Symbol] the reason why the SwitchHandler is called
      # @return [:prevent, nil] if :prevent, can_switch? will return false
      def on_switch_prevention(handler, pokemon, skill, reason)
        return if pokemon != @pokemon || pokemon.type_ghost?

        return handler.prevent_change do
          handler.scene.display_message_and_wait(message)
        end
      end

      # Function called when a Pokemon has actually switched with another one
      # @param _handler [Battle::Logic::SwitchHandler]
      # @param _who [PFM::PokemonBattler] Pokemon that is switched out
      # @param _with [PFM::PokemonBattler] Pokemon that is switched in
      def on_switch_event(_handler, _who, _with)
        nil
      end

      # Tell if the effect is dead or must be cleared
      # @note No counter check on purpose: this bind never expires on its own.
      # @return [Boolean]
      def dead?
        return false
      end

      private

      # Always the strength a Binding Band gives, independent of any item the origin may or may
      # not hold.
      # @return [Integer]
      def hp_factor
        return 6
      end
    end
  end
end
