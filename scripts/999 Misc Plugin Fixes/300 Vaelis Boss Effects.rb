module Battle
  module Effects
    class Boss
      # Shows the "is surpassing his limits!" message before a bar-loss effect procs.
      # @note Text 52, not 32: the plugin claims every id up to 48 for its own effects (32 is its
      #   Opportunist message), so ours sits in the first free block above them.
      # @param handler [Battle::Logic::DamageHandler]
      # @param target [PFM::PokemonBattler]
      def self.announce_bar_loss_effect(handler, target)
        handler.scene.display_message_and_wait(parse_text_with_pokemon(110_000, 52, target))
      end

      # Sets up Gravity when the boss loses a bar
      class GravitySurge < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target

          #Boss.announce_bar_loss_effect(handler, @target)
          handler.logic.terrain_effects.add(Battle::Effects::Gravity.new(handler.logic))
        end
      end

      register(:gravity_surge_boss, GravitySurge)

      # Sets up Psychic Terrain when the boss loses a bar
      class PsychicField < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target

          Boss.announce_bar_loss_effect(handler, @target)
          handler.logic.fterrain_change_handler.fterrain_change_with_process(:psychic_terrain, 5)
        end
      end

      register(:psychic_field_boss, PsychicField)

      # Sets up Grassy Terrain when the boss loses a bar
      class GrassyField < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target

          Boss.announce_bar_loss_effect(handler, @target)
          handler.logic.fterrain_change_handler.fterrain_change_with_process(:grassy_terrain, 5)
        end
      end

      register(:grassy_field_boss, GrassyField)

      # Sets up (or stacks) Spikes on the foe's side when the boss loses a bar
      class SpikeField < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target

          Boss.announce_bar_loss_effect(handler, @target)

          foe_bank = @target.bank == 0 ? 1 : 0
          # @type [Effects::Spikes]
          if (effect = handler.logic.bank_effects[foe_bank]&.get(:spikes))
            effect.empower
          else
            handler.logic.add_bank_effect(Battle::Effects::Spikes.new(handler.logic, foe_bank))
          end

          # Mock a Spikes move just to reuse its own animation (same trick as SecretPower's mock move).
          # Skip the animation when the foe's side has no one to show it on (e.g. the target that
          # broke this bar was Life Orb recoil after knocking out the last foe battler) — the mock
          # move's animation resolver falls back to the raw :target symbol when there's no target
          # sprite, which crashes on the first .x/.y it tries to read.
          foes = handler.logic.alive_battlers(foe_bank)
          if foes.any?
            spikes_move = Battle::Move.new(:spikes, 1, 1, handler.scene)
            spikes_move.send(:play_animation, @target, foes)
          end
          handler.scene.display_message_and_wait(parse_text(18, foe_bank == 0 ? 154 : 155))
        end
      end

      register(:spike_field_boss, SpikeField)

      # Exuviation (Shell Smash stat spread) when the boss loses a bar
      class ShellBurst < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target

          Boss.announce_bar_loss_effect(handler, @target)

          sc = handler.logic.stat_change_handler
          sc.stat_change_with_process(:atk, 2, @target)
          sc.stat_change_with_process(:dfe, -1, @target)
          sc.stat_change_with_process(:ats, 2, @target)
          sc.stat_change_with_process(:dfs, -1, @target)
          sc.stat_change_with_process(:spd, 2, @target)
        end
      end

      register(:shell_burst_boss, ShellBurst)

      # +1 Defense / +1 Sp. Atk when the boss loses a bar
      class IronFocus < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target

          Boss.announce_bar_loss_effect(handler, @target)

          sc = handler.logic.stat_change_handler
          sc.stat_change_with_process(:dfe, 1, @target)
          sc.stat_change_with_process(:ats, 1, @target)
        end
      end

      register(:iron_focus_boss, IronFocus)

      # +1 Attack when the boss loses a bar
      class PowerSurge < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target

          Boss.announce_bar_loss_effect(handler, @target)
          handler.logic.stat_change_handler.stat_change_with_process(:atk, 1, @target)
        end
      end

      register(:power_surge_boss, PowerSurge)
    end
  end
end
