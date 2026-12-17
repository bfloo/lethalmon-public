module Battle
  module Effects
    class Boss
      # Whether a one-shot, bar-threshold-triggered effect should act now: it's about the right
      # target, hasn't already fired, and the target's remaining bars have crossed down to/below the
      # threshold. Doesn't mark anything fired — call #mark_triggered! once the caller actually
      # commits to acting, since some effects need to defer that (ex: a forced SOS call whose slot is
      # occupied should retry on a later break instead of burning its one shot).
      # @param target [PFM::PokemonBattler]
      # @param threshold [Integer]
      # @return [Boolean]
      def bar_threshold_crossed?(target, threshold)
        return false if target != @target || @triggered

        return target.nb_bars_hp <= threshold
      end

      # Remember this one-shot effect has fired, so bar_threshold_crossed? stops returning true.
      def mark_triggered!
        @triggered = true
      end

      # Mixin for a registry mapping a boss_effects symbol to a bar threshold plus an effect-specific
      # payload (ex: a build block, a moveset array), wiring the symbol to an effect class via
      # Boss.register. A registry extends this and defines its own #register(db_symbol,
      # at_bars_remaining:, ...) that validates its own payload, then calls #store_bar_threshold.
      module BarThresholdRegistry
        # Configuration registered for a symbol, if any.
        # @param db_symbol [Symbol]
        # @return [Hash, nil]
        def config_for(db_symbol)
          configs[db_symbol]
        end

        private

        # @return [Hash{Symbol => Hash}]
        def configs
          @configs ||= {}
        end

        # Validate the shared at_bars_remaining setting, store the config, and wire db_symbol to
        # effect_class.
        # @param db_symbol [Symbol] symbol to reference in boss_effects: [...]
        # @param effect_class [Class<Boss>]
        # @param at_bars_remaining [Integer] bar count at or below which the effect fires
        # @param payload [Hash] effect-specific extra config
        def store_bar_threshold(db_symbol, effect_class, at_bars_remaining:, **payload)
          raise "#{db_symbol}: at_bars_remaining must be a positive Integer" \
            unless at_bars_remaining.is_a?(Integer) && at_bars_remaining.positive?

          configs[db_symbol] = payload.merge(at_bars_remaining: at_bars_remaining)
          Boss.register(db_symbol, effect_class)
        end
      end
    end
  end
end
