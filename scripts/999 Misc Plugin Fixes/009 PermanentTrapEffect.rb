module Battle
  module Effects
    class Boss
      # Configuration registry for a permanent bind on the opposing side: ties a boss_effects symbol
      # to the bar threshold that triggers it and which move's flavor (message, Binding Band-strength
      # damage) it borrows. Wires the symbol to Battle::Effects::Boss::PermanentTrap automatically.
      module PermanentTrapRegistry
        extend BarThresholdRegistry

        class << self
          # Register a scripted permanent trap usable as a boss_effects: [...] symbol.
          # @param db_symbol [Symbol] symbol to reference in boss_effects: [...]
          # @param at_bars_remaining [Integer] bar count at or below which the trap is set
          # @param move [Symbol] db_symbol of the binding move whose flavor (message, mock animation)
          #   this trap borrows — ex: :sand_tomb, :fire_spin
          # @param announce [Integer, nil] Data/Text/Dialogs/110000.csv id announcing the trap, if any
          def register(db_symbol, at_bars_remaining:, move:, announce: nil)
            store_bar_threshold(db_symbol, PermanentTrap, at_bars_remaining: at_bars_remaining, move: move, announce: announce)
          end
        end
      end

      # Traps every alive foe in a permanent bind (PersistentBind, see
      # 999 Misc Plugin Fixes/007 Persistent Bind.rb) once the target reaches the bar threshold
      # declared through PermanentTrapRegistry.register — at Binding Band strength (1/6 max HP per
      # turn) regardless of any item this boss may or may not hold, and it never wears off or
      # releases the foe when this boss faints.
      class PermanentTrap < Boss
        def on_bar_break(handler, target, skill)
          config = PermanentTrapRegistry.config_for(@db_symbol)
          return log_error("Boss permanent trap #{@db_symbol} was never registered") unless config
          return unless bar_threshold_crossed?(target, config[:at_bars_remaining])

          mark_triggered!
          if config[:announce]
            handler.scene.display_message_and_wait(parse_text_with_pokemon(110_000, config[:announce], @target))
          end

          foe_bank = @target.bank.zero? ? 1 : 0
          trap_move = Battle::Move.new(config[:move], 1, 1, handler.scene)
          handler.logic.alive_battlers(foe_bank).each do |foe|
            next if foe.effects.has?(:bind)

            foe.effects.add(Battle::Effects::PersistentBind.new(handler.logic, foe, @target, Float::INFINITY, trap_move))
          end
        end
      end
    end
  end
end
