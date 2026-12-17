# Baton Pass must not crash when the user carries an effect that is not tied to it.
#
# Battle::Effects::BatonPass#switch_effects calls on_baton_pass_switch on every effect of the user,
# but only PokemonTiedEffectBase defines it. Some plain EffectBase effects live in a battler's
# effects too: Tablets/Beads/Vessel/Sword of Ruin put one on every other battler on the field.
# So a creature facing Ting-Lu, Chien-Pao, Wo-Chien or Chi-Yu that used Baton Pass raised
# NoMethodError (undefined method `on_baton_pass_switch' for #<Battle::Effects::TabletsOfRuin>).
#
# EffectBase already gives every other effect hook a default that does nothing: on_baton_pass_switch
# gets one too, so an effect that isn't tied to a creature is never passed.
module Battle
  module Effects
    class EffectBase
      # Function called when a Pokemon initialize a transfer of its effects using Baton Pass
      # @param with [PFM::PokemonBattler] the pokemon switched in
      # @return [Boolean] if the effect has been transfered
      def on_baton_pass_switch(with)
        return false
      end
    end
  end
end
