# When a Pokemon that isn't on the field (party position -1) has a status cured through
# StatusChangeHandler#status_change (e.g. Full Heal used from the bag on a benched Pokemon), it
# unconditionally calls Visual#refresh_info_bar(target). DamageHandler#heal_change already guards
# this case (position == -1 ? direct hp change : show_hp_animations), but StatusChangeHandler has
# no equivalent guard.
#
# Visual#refresh_info_bar looks up @info_bars.dig(pokemon.bank, pokemon.position). @info_bars[bank]
# is a plain Ruby Array indexed 0..n-1 for the Pokemon actually on the field — there's no slot for
# -1. Array#dig(-1) doesn't return nil like a Hash would: it behaves like Array#[](-1) and returns
# the LAST element of the array, i.e. the info bar currently showing whichever Pokemon occupies the
# field's highest active position. `bar.pokemon = pokemon` then reassigns that unrelated, visible
# info bar sprite to the benched Pokemon's data, making its HP bar flash/overlap the active
# Pokemon's bar on screen.
#
# Fix: skip the refresh entirely for benched Pokemon, mirroring the existing guard in
# DamageHandler#heal_change.
module Battle
  class Visual
    def refresh_info_bar(pokemon)
      return if pokemon.position == -1

      # @type [BattleUI::InfoBar]
      bar = @info_bars.dig(pokemon.bank, pokemon.position)
      @team_info[pokemon.bank]&.refresh
      return log_error("No battle bar at position #{pokemon.bank}, #{pokemon.position}") unless bar

      bar.pokemon = pokemon
    end
  end
end
