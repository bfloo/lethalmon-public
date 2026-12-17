# Kyogre & Groudon's Primal Reversion never sticks in battle: BlueOrb/RedOrb#on_switch_event calls
# with.primal_evolve, which calls form_calibrate(:primal) — that runs
# PFM::Pokemon::FORM_CALIBRATE[:kyogre/:groudon], whose proc sets @form = primal_form(:primal).
# PSDK's PFM::Pokemon#primal_form hardcodes that index to 1, but this project's Studio data
# (Data/Studio/pokemon/kyogre.json & groudon.json) only defines forms 0 (base) and 30 (Primal),
# matching the Mega Evolution convention used everywhere else in this project.
# form_calibrate then resets @form back to 0 right away because form 1 doesn't exist in the
# creature's forms list (pokemonsdk/scripts/4 Systems/000 General/1 PFM/2 Pokemon/500 Pokemon
# Forms.rb:137), so the Pokemon silently reverts to its base form even though primal_evolve's
# @primal_reverted bookkeeping (and the ability swap) already ran.
#
# Fix: return the data-backed index (30) instead of the wrong hardcoded 1.
module PFM
  class Pokemon
    module FixPrimalFormIndex
      # Determine the primal form of Groudon & Kyogre
      # @param reason [Symbol]
      # @return [Integer] the primal form index when reverting, 0 otherwise
      def primal_form(reason)
        return 30 if reason == :primal

        return 0
      end
    end
    prepend FixPrimalFormIndex
  end
end
