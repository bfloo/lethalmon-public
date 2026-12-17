module Battle
  module Effects
    class Boss
      # Clears the target's status, confusion and infatuation every time it loses a bar. Silent when
      # there is nothing to clear, or the flourish message would fire on every single break.
      # @note Message: Data/Text/Dialogs/110000.csv, id 56 ("shakes off every status ailment!").
      class StatusClear < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target
          return unless @target.status? || @target.confused? || @target.effects.has?(:attract)

          handler.scene.display_message_and_wait(parse_text_with_pokemon(110_000, 56, @target))

          status_handler = handler.logic.status_change_handler
          status_handler.status_change(:cure, @target) if @target.status?
          status_handler.status_change(:confuse_cure, @target) if @target.confused?
          @target.effects.delete(:attract) if @target.effects.has?(:attract)
        end
      end

      register(:status_clear_boss, StatusClear)

      # Every 2 bars the target loses, brings every stat stage back to neutral: its own drops, and
      # the buffs of whoever stands opposite it. Buffs on its own side and drops on the opposing side
      # are left untouched. Silent when there is nothing to reset.
      # @note Message: Data/Text/Dialogs/110000.csv, id 60 ("wipes away every stat change...").
      class StatReset < Boss
        # Number of bar losses between two resets
        PERIOD = 2

        def on_bar_break(handler, target, skill)
          return if target != @target

          @breaks = (@breaks || 0) + 1
          return unless (@breaks % PERIOD).zero?

          foe_bank = @target.bank.zero? ? 1 : 0
          corrections = stages_to_reset(handler, @target.bank, drops: true) + stages_to_reset(handler, foe_bank, drops: false)
          return if corrections.empty?

          handler.scene.display_message_and_wait(parse_text_with_pokemon(110_000, 60, @target))

          stat_handler = handler.logic.stat_change_handler
          corrections.each { |battler, stat, stage| stat_handler.stat_change_with_process(stat, -stage, battler, no_message: false) }
        end

        private

        # Every [battler, stat, stage] triple on a bank whose stage matches the requested sign.
        # @param handler [Battle::Logic::DamageHandler]
        # @param bank [Integer]
        # @param drops [Boolean] true collects negative stages (drops), false collects positive stages (buffs)
        # @return [Array<Array(PFM::PokemonBattler, Symbol, Integer)>]
        def stages_to_reset(handler, bank, drops:)
          handler.logic.alive_battlers(bank).flat_map do |battler|
            Battle::Logic::StatChangeHandler::ALL_STATS.filter_map do |stat|
              stage = battler.battle_stage[Battle::Logic::StatChangeHandler::STAT_INDEX[stat]]
              next if stage.zero? || (drops ? stage.positive? : stage.negative?)

              [battler, stat, stage]
            end
          end
        end
      end

      register(:stat_reset_boss, StatReset)

      # +1 Attack / Defense / Speed / Sp. Atk / Sp. Def once the target is down to its last bar.
      # Bar count agnostic (checks nb_bars_hp <= 1), so it fires exactly once regardless of how many
      # bars the boss started with. Shares Boss.announce_bar_loss_effect (110000/52, "is surpassing
      # his limits!") with the other stat-surge effects (ShellBurst, IronFocus, PowerSurge) on purpose
      # — they're the same kind of moment, unlike StatusClear/StatReset/MovesetSwap which each get
      # their own message.
      class LastStandSurge < Boss
        def on_bar_break(handler, target, skill)
          return unless bar_threshold_crossed?(target, 1)

          mark_triggered!
          Boss.announce_bar_loss_effect(handler, @target)

          sc = handler.logic.stat_change_handler
          %i[atk dfe spd ats dfs].each { |stat| sc.stat_change_with_process(stat, 1, @target) }
        end
      end

      register(:last_stand_surge_boss, LastStandSurge)

      # Traps every alive foe in a permanent Sand Tomb-strength bind once the target is down to its
      # last bar. Bar count agnostic (at_bars_remaining: 1), so it fires exactly once regardless of
      # how many bars the boss started with. Built on the generic PermanentTrapRegistry (see
      # 999 Misc Plugin Fixes/1 SOS Battle/050 PermanentTrapEffect.rb), kept as a ready-made symbol
      # since "last bar, Sand Tomb" is the combination Kyogre/Zygarde already share.
      Boss::PermanentTrapRegistry.register(:sand_trap_boss, at_bars_remaining: 1, move: :sand_tomb, announce: 76)
    end
  end
end
