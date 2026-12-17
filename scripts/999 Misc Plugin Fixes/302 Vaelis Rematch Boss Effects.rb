module Battle
  module Effects
    class Boss
      # Pheromosa's rematch effect: -1 Defense on the foe's active Pokemon and sets Sticky Web on
      # their side of the field when the boss loses a bar. Guards against the foe's side having no
      # living battler (ex: the boss's own recoil/Life Orb finished the trade at the same time), same
      # caution as SpikeField above for the stat drop; the hazard itself is set regardless since it
      # doesn't need a target.
      class BeastWeb < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target

          Boss.announce_bar_loss_effect(handler, @target)

          foe_bank = @target.bank == 0 ? 1 : 0
          if (foe = handler.logic.alive_battlers(foe_bank).first)
            handler.logic.stat_change_handler.stat_change_with_process(:dfe, -1, foe)
          end

          return if handler.logic.bank_effects[foe_bank]&.get(:sticky_web)

          handler.logic.add_bank_effect(Battle::Effects::StickyWeb.new(handler.logic, foe_bank, @target))
          handler.scene.display_message_and_wait(parse_text(18, foe_bank == 0 ? 214 : 215))
        end
      end

      register(:beast_web_boss, BeastWeb)

      # Excadrill's rematch effect: whips up a Sandstorm (5 turns, same duration as the terrain
      # effects above) when the boss loses a bar.
      class SandField < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target

          Boss.announce_bar_loss_effect(handler, @target)
          handler.logic.weather_change_handler.weather_change_with_process(:sandstorm, 5)
        end
      end

      register(:sand_field_boss, SandField)

      # Primarina's rematch effect: summons Rain (5 turns) when the boss loses a bar.
      class RainField < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target

          Boss.announce_bar_loss_effect(handler, @target)
          handler.logic.weather_change_handler.weather_change_with_process(:rain, 5)
        end
      end

      register(:rain_field_boss, RainField)

      # Zapdos-Galar's rematch effect: a Whirlwind/Dragon Tail-style forced switch on the foe's
      # active Pokemon when the boss loses a bar (mirrors Battle::Move::ForceSwitch#deal_effect).
      # Silently no-ops if the foe has no other living Pokemon to switch in, so it can never crash
      # the battle on the foe's last standing Pokemon.
      class CycloneSwitch < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target

          foe_bank = @target.bank == 0 ? 1 : 0
          foe = handler.logic.alive_battlers(foe_bank).first
          return unless foe && handler.logic.switch_handler.can_switch?(foe, nil)

          candidates = handler.logic.alive_battlers_without_check(foe_bank).select { |p| p.party_id == foe.party_id && p.position == -1 }
          return if candidates.empty?

          Boss.announce_bar_loss_effect(handler, @target)
          handler.logic.cancel_queued_attack(foe)
          handler.logic.switch_request << { who: foe, with: candidates.sample }
        end
      end

      register(:cyclone_switch_boss, CycloneSwitch)

      # Blacephalon's rematch effect: bolts Sheer Force's move-power/status-immunity mechanic on
      # top of its real ability when the boss loses a bar, instead of replacing it. Beast Boost
      # stays @target's actual ability (still shows its own banner and still triggers on KO) — this
      # adds a standalone Ability effect instance straight to the target's generic effects list
      # (the same list move effects like Leech Seed live in, dispatched by Logic#each_effects
      # alongside move/terrain/bank/item effects), which is how it ends up cumulative rather than a
      # straight swap like Battle::Effects::Boss::RespecRegistry's ability: option would do (that
      # option overwrites @ability itself, see Kyogre/Groudon's respec builds).
      class SheerForceOverlay < Boss
        def on_bar_break(handler, target, skill)
          return if target != @target
          return if @target.effects.has?(:sheer_force)

          Boss.announce_bar_loss_effect(handler, @target)
          @target.effects.add(Battle::Effects::Ability.new(handler.logic, @target, :sheer_force))
        end
      end

      register(:blacephalon_sheer_force_boss, SheerForceOverlay)
    end
  end
end
