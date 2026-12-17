# As One must not crash when its holder is not Ice Rider or Shadow Rider Calyrex.
#
# Battle::Effects::Ability::AsOne picks the stat its Moxie part boosts from the holder's form
# (1 => Attack, 2 => Special Attack) and returns nil for any other form. Moxie#on_post_damage_death
# then calls stat_increasable?(nil, ...), which indexes battle_stage with nil and raises a TypeError
# as soon as the holder knocks out a foe. With the Randomizer handing As One to any species, any
# holder in form 0 (or a form above 2) crashes the battle on its first KO.
#
# Without a stat to boost, the KO boost is now skipped. The Unnerve part (foes cannot eat Berries)
# and the switch-in message still work for every holder.
module Battle
  module Effects
    class Ability
      class AsOne
        module NoStatNoBoost
          # @param handler [Battle::Logic::DamageHandler]
          # @param hp [Integer] number of hp (damage) dealt
          # @param target [PFM::PokemonBattler]
          # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
          # @param skill [Battle::Move, nil] Potential move used
          def on_post_damage_death(handler, hp, target, launcher, skill)
            return unless boosted_stat

            super
          end
        end
        prepend NoStatNoBoost
      end
    end
  end
end
