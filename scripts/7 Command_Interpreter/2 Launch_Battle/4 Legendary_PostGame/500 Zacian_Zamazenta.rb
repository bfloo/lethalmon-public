module Battle
  module Effects
    class Boss
      # Zamazenta-specific: the item swap (Rusted Shield -> Leftovers) at its last 2 bars — the one
      # thing RespecRegistry (used for the nature/moveset half of this same build change, registered
      # alongside this symbol in boss_effects: below) has no slot for. Routed through the real
      # ItemChangeHandler (not a raw ivar write) so on_pre_item_change/on_post_item_change still
      # fire normally for whatever else is listening.
      # @note Zacian's own two sets are identical bar for bar (same ability/nature/item/EVs, moves
      #   just reordered) so it needs no equivalent effect.
      class ZamazentaItemSwap < Boss
        def on_bar_break(handler, target, skill)
          return unless bar_threshold_crossed?(target, 2)

          mark_triggered!
          handler.logic.item_change_handler.change_item(:leftovers, true, @target)
        end
      end

      register(:zamazenta_item_swap_boss, ZamazentaItemSwap)

      # Permanent, bidirectional team bond for this fight: the instant either of them resolves an
      # attack, the other one's own queued attack (if it still has one this turn) is moved to
      # execute right after it — nothing else can land in between — with the After You animation
      # playing on the follower as the cue. Registered once, attached to both Zacian's and
      # Zamazenta's boss_effects: each carrier gets its own instance (@target differs), so whichever
      # of the two acts first triggers its own instance and pulls the other one up.
      # @note In practice Zacian is faster in both of its builds, so it already acts first every
      #   turn; when its instance then fires, Zamazenta's own instance later finds nothing left to
      #   pull (Zacian's attack action was already consumed) and simply no-ops — no double
      #   animation, no crash. The bidirectionality only matters if something reverses their order
      #   for a turn (Trick Room, a priority move, Zacian skipping its action to full paralysis/
      #   sleep/flinch, ...): whichever of the two still gets to act first that turn now correctly
      #   pulls the other right after it.
      class AfterYouBond < Boss
        def on_post_action_event(logic, scene, battlers)
          action = logic.current_action
          return unless action.is_a?(Battle::Actions::Attack)
          return unless Battle::Actions::Attack.from(action).launcher == @target
          return if @target.dead?

          partner = battlers.find { |battler| battler.bank == @target.bank && battler != @target }
          return unless partner
          return unless logic.play_attack_next(partner)

          play_bond_animation(scene, partner)
        end

        private

        # @param scene [Battle::Scene]
        # @param partner [PFM::PokemonBattler] the ally about to act next
        def play_bond_animation(scene, partner)
          @after_you_move ||= Battle::Move.new(:after_you, 1, 1, scene)
          @after_you_move.send(:play_animation, @target, [partner])
        end
      end

      register(:zacian_zamazenta_bond_boss, AfterYouBond)
    end
  end
end

class Interpreter
  # Launches the Zacian & Zamazenta double boss fight.
  #
  # Both enter already in Crowned Sword/Crowned Shield form (form: 1, no orb/item detection needed —
  # see the item-based FORM_CALIBRATE hooks, which only fire on explicit give/take actions, never on
  # generate_from_hash). Each has its own independent 5-bar HP pool; only Zamazenta's build actually
  # changes (2 bars left: Impish, Body Press + Light Screen replace Close Combat + Helping Hand via
  # RespecRegistry, Rusted Shield swaps for Leftovers via ZamazentaItemSwap above) — Zacian's two
  # sets are the same moves just reordered so no respec is registered for it.
  #
  # The After You bond (AfterYouBond, registered above) is attached to both boss_effects: lists, so
  # whichever of the two ends up acting first in a turn pulls the other one up right after it.
  #
  # No SOS calls for this fight, unlike Kyogre/Zygarde/Giratina — it's a straight double battle.
  def start_zacian_zamazenta_fight
    level = highest_level

    Battle::Effects::Boss::RespecRegistry.register(:zamazenta_respec, at_bars_remaining: 2,
                                                    nature: 8, # Impish (Data/Studio/natures/impish.json)
                                                    moves: %i[behemoth_bash body_press psychic_fangs light_screen])

    zacian = PFM::Pokemon.generate_from_hash(
      id: :zacian, form: 1, level: level,
      ability: :intrepid_sword, item: :rusted_sword,
      moves: %i[ice_fang swords_dance play_rough behemoth_blade],
      stats: [31, 31, 31, 31, 31, 31], nature: :jolly,
      boss: true, nb_bars_hp: 5, boss_aura: :fairy, boss_flare: true,
      boss_effects: %i[
        zacian_zamazenta_bond_boss
      ]
    )

    zamazenta = PFM::Pokemon.generate_from_hash(
      id: :zamazenta, form: 1, level: level,
      ability: :dauntless_shield, item: :rusted_shield,
      moves: %i[behemoth_bash close_combat psychic_fangs helping_hand],
      stats: [31, 31, 31, 31, 31, 31], nature: :jolly,
      boss: true, nb_bars_hp: 5, boss_aura: :fighting, boss_flare: true,
      boss_effects: %i[
        zamazenta_respec
        zamazenta_item_swap_boss
        zacian_zamazenta_bond_boss
      ]
    )

    call_battle_boss(zacian, zamazenta, battle_id: 600)
  end
end
