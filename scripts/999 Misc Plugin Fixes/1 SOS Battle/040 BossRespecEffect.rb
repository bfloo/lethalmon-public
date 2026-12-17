module Battle
  module Effects
    class Boss
      # Configuration registry for a scripted boss "build change": nature, IVs, EVs, moveset and/or
      # ability, any subset of which can change at once. Ties a boss_effects symbol to the bar
      # threshold that triggers it. Wires the symbol to Battle::Effects::Boss::Respec automatically.
      module RespecRegistry
        extend BarThresholdRegistry

        class << self
          # Register a scripted respec usable as a boss_effects: [...] symbol.
          # @param db_symbol [Symbol] symbol to reference in boss_effects: [...]
          # @param at_bars_remaining [Integer] bar count at or below which the respec fires
          # @param nature [Integer, nil] new nature
          # @param stats [Array<Integer>, nil] new IVs, [hp, atk, dfe, spd, ats, dfs]
          # @param bonus [Array<Integer>, nil] new EVs, [hp, atk, dfe, spd, ats, dfs]
          # @param moves [Array<Symbol>, nil] full replacement moveset, in order
          # @param ability [Symbol, Integer, nil] new ability — shows the ability banner, not the
          #   generic bar-loss flourish, since this is really an ability activating
          def register(db_symbol, at_bars_remaining:, nature: nil, stats: nil, bonus: nil, moves: nil, ability: nil)
            store_bar_threshold(db_symbol, Respec, at_bars_remaining: at_bars_remaining,
                                 nature: nature, stats: stats, bonus: bonus, moves: moves, ability: ability)
          end
        end
      end

      # Scripted boss build change, firing once, deterministically, as soon as the boss reaches the
      # bar threshold declared through RespecRegistry.register. Preserves the HP deficit across
      # whatever max HP change the new build brings, the same adjustment FormChange (and Power
      # Construct natively) make.
      class Respec < Boss
        # Order IV/EV arrays are given in.
        STATS_ORDER = %i[hp atk dfe spd ats dfs].freeze

        def on_bar_break(handler, target, skill)
          config = RespecRegistry.config_for(@db_symbol)
          return log_error("Boss respec #{@db_symbol} was never registered") unless config
          return unless bar_threshold_crossed?(target, config[:at_bars_remaining])

          mark_triggered!
          Boss.announce_bar_loss_effect(handler, @target) unless config[:ability]
          apply_respec(handler, config)
        end

        private

        # @param handler [Battle::Logic::DamageHandler]
        # @param config [Hash]
        def apply_respec(handler, config)
          previous_max_hp = @target.max_hp

          config[:stats]&.each_with_index { |value, i| @target.send(:"iv_#{STATS_ORDER[i]}=", value) }
          config[:bonus]&.each_with_index { |value, i| @target.send(:"ev_#{STATS_ORDER[i]}=", value) }
          @target.nature = config[:nature] if config[:nature]
          Boss.swap_moveset(@target, config[:moves], handler.scene) if config[:moves]

          @target.hp += @target.max_hp - previous_max_hp

          apply_ability(handler, config[:ability]) if config[:ability]
        end

        # Switch the ability like a real ability activating: the name banner first, this new ability
        # then speaks for itself the next time it triggers.
        # @param handler [Battle::Logic::DamageHandler]
        # @param ability [Symbol, Integer]
        def apply_ability(handler, ability)
          @target.force_ability!(ability)
          handler.scene.visual.show_ability(@target)
        end
      end
    end
  end
end
