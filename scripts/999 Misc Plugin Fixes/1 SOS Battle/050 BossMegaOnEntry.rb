module Battle
  module Effects
    class Boss
      # Mega Evolves the boss the moment it enters the battle (before the first action choice), with
      # the Mega animation and message, no Mega Stone needed. Reuses MegaBoss's own Mega Evolution
      # (form 30 via PFM::Pokemon#boss_mega_evolve), so it also covers species whose Mega doesn't go
      # through a Mega Stone — ex: Rayquaza, which has no "gemme" evolution entry for
      # force_mega_evolve! to read.
      # @note Fired from SwitchHandler#execute_primal_reversion_switch_event (below), i.e. before the
      #   switch-in effects loop: the base form's ability never announces itself (no Air Lock banner
      #   for Rayquaza), and the Mega form's ability (Delta Stream) then triggers once, naturally,
      #   from that same loop — hence refresh_ability doing nothing here.
      # @note If the entry hook somehow never fires, the inherited on_bar_break still Mega Evolves the
      #   boss on its first bar break, the same as mega_boss.
      class MegaOnEntry < Mega
        # Mega Evolve the boss as it enters the battle.
        # @param handler [Battle::Logic::SwitchHandler]
        def on_entry_transform(handler)
          return if @transformed

          mega_evolution(handler.scene)
        end

        private

        # The switch-in effects loop right after this already runs the new ability's switch-in hook.
        # @param scene [Battle::Scene]
        def refresh_ability(scene)
          nil && scene
        end
      end

      register(:mega_on_entry_boss, MegaOnEntry)
    end
  end

  class Logic
    class SwitchHandler
      module BossMegaOnEntryHook
        private

        # Same pre-effects slot as the Primal Reversion orbs: the transformation lands before any
        # switch-in ability of the creature entering.
        # @param who [PFM::PokemonBattler] Pokemon who is switched out
        # @param with [PFM::PokemonBattler] Pokemon who is switched in
        def execute_primal_reversion_switch_event(who, with)
          super
          return unless with&.boss?

          with.boss_effects.grep(Effects::Boss::MegaOnEntry).each { |effect| effect.on_entry_transform(self) }
        end
      end

      prepend BossMegaOnEntryHook
    end
  end
end
