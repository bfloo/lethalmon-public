module Battle
  module Effects
    class Boss
      # Configuration registry for scripted moveset swaps: ties a boss_effects symbol to the bar
      # threshold that triggers it and the full replacement moveset. Wires the symbol to
      # Battle::Effects::Boss::MovesetSwap automatically, so a game creator only ever calls #register.
      module MovesetSwapRegistry
        extend BarThresholdRegistry

        class << self
          # Register a scripted moveset swap usable as a boss_effects: [...] symbol.
          # @param db_symbol [Symbol] symbol to reference in boss_effects: [...]
          # @param at_bars_remaining [Integer] bar count at or below which the swap fires
          # @param moves [Array<Symbol>] full replacement moveset, in order
          def register(db_symbol, at_bars_remaining:, moves:)
            raise "Boss moveset swap #{db_symbol}: moves must reference known moves" \
              unless moves.is_a?(Array) && moves.any? && moves.all? { |m| data_move(m).db_symbol != :__undef__ }

            store_bar_threshold(db_symbol, MovesetSwap, at_bars_remaining: at_bars_remaining, moves: moves)
          end
        end
      end

      # Scripted moveset swap, firing once, deterministically, as soon as the boss reaches the bar
      # threshold declared through MovesetSwapRegistry.register.
      # @note Message: Data/Text/Dialogs/110000.csv, id 68 ("changes its fighting style!").
      class MovesetSwap < Boss
        def on_bar_break(handler, target, skill)
          config = MovesetSwapRegistry.config_for(@db_symbol)
          return log_error("Boss moveset swap #{@db_symbol} was never registered") unless config
          return unless bar_threshold_crossed?(target, config[:at_bars_remaining])

          mark_triggered!
          handler.scene.display_message_and_wait(parse_text_with_pokemon(110_000, 68, @target))
          Boss.swap_moveset(target, config[:moves], handler.scene)
        end
      end
    end
  end
end
