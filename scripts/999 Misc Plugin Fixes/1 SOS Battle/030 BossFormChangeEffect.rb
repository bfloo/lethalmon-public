module Battle
  module Effects
    class Boss
      # Configuration registry for scripted boss form changes: ties a boss_effects symbol to the bar
      # threshold that triggers it, the form to switch to, and (optionally) the ability that comes
      # with it. Wires the symbol to Battle::Effects::Boss::FormChange automatically.
      module FormChangeRegistry
        extend BarThresholdRegistry

        class << self
          # Register a scripted form change usable as a boss_effects: [...] symbol.
          # @param db_symbol [Symbol] symbol to reference in boss_effects: [...]
          # @param at_bars_remaining [Integer] bar count at or below which the change fires
          # @param form [Integer] form to switch to
          # @param ability [Symbol, Integer, nil] ability that comes with the new form, if it changes
          def register(db_symbol, at_bars_remaining:, form:, ability: nil)
            raise "Boss form change #{db_symbol}: form must be a non-negative Integer" \
              unless form.is_a?(Integer) && form >= 0

            store_bar_threshold(db_symbol, FormChange, at_bars_remaining: at_bars_remaining, form: form, ability: ability)
          end
        end
      end

      # Scripted form change, firing once, deterministically, as soon as the boss reaches the bar
      # threshold declared through FormChangeRegistry.register. Plays the same clean mosaic
      # transition Mimikyu/Castform/Power Construct use instead of a hard sprite cut, and preserves
      # the HP deficit across whatever max HP change the new form brings, the same adjustment
      # Power Construct makes for Zygarde's own 50%/100% switch.
      # @note Message: Data/Text/Dialogs/110000.csv, id 72 ("reveals its true form!").
      class FormChange < Boss
        def on_bar_break(handler, target, skill)
          config = FormChangeRegistry.config_for(@db_symbol)
          return log_error("Boss form change #{@db_symbol} was never registered") unless config
          return unless bar_threshold_crossed?(target, config[:at_bars_remaining])

          mark_triggered!
          previous_max_hp = target.max_hp
          target.force_form!(config[:form], config[:ability])
          target.hp += target.max_hp - previous_max_hp

          handler.scene.visual.show_switch_form_animation(target)
          handler.scene.display_message_and_wait(parse_text_with_pokemon(110_000, 72, target))
        end
      end
    end
  end
end
