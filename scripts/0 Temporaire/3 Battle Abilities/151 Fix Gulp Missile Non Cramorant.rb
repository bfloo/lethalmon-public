# Gulp Missile only works for Cramorant, and Cramorant keeps it while switching forms.
#
# Battle::Effects::Ability::GulpMissile never checks who holds it: it reads the holder's form and
# relies on form_calibrate(:arrokuda / :pikachu / :base), which only means something for Cramorant
# (FORM_CALIBRATE[:cramorant]). With the Randomizer handing Gulp Missile to any species:
# - a holder already in a form other than 0 (regional form, Arceus with a plate, Zygarde...) is
#   treated as carrying a prey from the start. Every damaging hit it takes deals 1/4 max HP to the
#   attacker plus Defense -1 or paralysis, and form_calibrate(:base) never brings it back to form 0,
#   so this repeats on every hit for the whole battle;
# - a holder in form 0 replays the form switch animation on every Surf/Dive for nothing.
# As in the official games, the ability now does nothing on any other species.
#
# Cramorant itself: form_calibrate ends with update_ability, and the Randomizer in :random mode
# caches the rolled ability per species *and form*. Switching to form 1/2 mid-battle then rolls a
# new ability, so a Cramorant that randomly got Gulp Missile could lose it the moment it catches a
# prey. The ability held before the form switch is restored right after it.
#
# on_post_damage_death is an alias of the original on_post_damage, so it is overridden too.
module Battle
  module Effects
    class Ability
      class GulpMissile
        module CramorantOnly
          # @param handler [Battle::Logic::DamageHandler]
          # @param hp [Integer] number of hp (damage) dealt
          # @param target [PFM::PokemonBattler]
          # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
          # @param skill [Battle::Move, nil] Potential move used
          def on_post_damage(handler, hp, target, launcher, skill)
            return unless @target.db_symbol == :cramorant

            super
          end

          # @param handler [Battle::Logic::DamageHandler]
          # @param hp [Integer] number of hp (damage) dealt
          # @param target [PFM::PokemonBattler]
          # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
          # @param skill [Battle::Move, nil] Potential move used
          def on_post_damage_death(handler, hp, target, launcher, skill)
            return unless @target.db_symbol == :cramorant

            super
          end

          private

          def catch_prey(handler, hp, target, launcher, skill)
            keep_ability { super }
          end

          def spit_out_prey(handler, hp, target, launcher, skill)
            keep_ability { super }
          end

          # Restore the holder's ability after a form switch re-rolled it
          def keep_ability
            ability = @target.instance_variable_get(:@ability)
            yield
          ensure
            @target.instance_variable_set(:@ability, ability)
          end
        end
        prepend CramorantOnly
      end
    end
  end
end
