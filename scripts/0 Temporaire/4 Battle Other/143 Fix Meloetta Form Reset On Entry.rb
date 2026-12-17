# A Meloetta created directly in Pirouette form (form: 1) — via PFM::Pokemon.generate_from_hash
# for a wild call_battle_wild, a boss's own build, or a SOSBattles::BossCallRegistry reinforcement
# (see Giratina's giratina_calls_meloetta in 300 Giratina.rb) — reverts to Aria form the instant it
# steps onto the field, before the player ever sees Pirouette.
#
# Culprit: PFM::Pokemon::FORM_CALIBRATE[:meloetta] only keeps form 1 for reason :dance (Relic Song),
# resetting to 0 for anything else. SwitchHandler#execute_meloetta_switch_event fires that
# calibration with reason :none on every switch event where `who` (the Pokemon leaving the field)
# is Meloetta — and Battle::Logic::SwitchHandler#execute_switch_events / Scene#show_enter_event /
# FieldGrowth#execute_entry_events all document that a battle-opening send-out (first appearance,
# whether the battle's starting Pokemon or a mid-battle reinforcement) calls that with who == with,
# since there's no real "departing" Pokemon yet. That send-out gets wrongly treated as a switch-out
# and loses its scripted form before its first turn.
#
# Fix: only run the Aria-reset when who != with, i.e. on a genuine switch-out (the Pokemon actually
# leaving the field for another party member). A battle-opening send-out — an SOS reinforcement
# included — keeps whatever form it was built with. Mid-battle switch-outs, fainting, and Relic
# Song still behave exactly as PSDK intends.
module Battle
  class Logic
    class SwitchHandler
      module KeepEntryForm
        # @param who [PFM::PokemonBattler] Pokemon who is switched out
        # @param with [PFM::PokemonBattler, nil] Pokemon who is switched in
        def execute_meloetta_switch_event(who, with)
          return if who == with

          super
        end
      end
      prepend KeepEntryForm
    end
  end
end
