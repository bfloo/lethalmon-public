# Ice Face only works for Eiscue, and Eiscue keeps it while switching forms.
#
# Battle::Effects::Ability::IceFace never checks who holds it: it treats form 0 as "ice cube intact"
# and relies on form_calibrate(:battle / :base), which only means something for Eiscue
# (FORM_CALIBRATE[:eiscue]). With the Randomizer handing Ice Face to any species, a holder in form 0
# blocks the first physical hit, then form_calibrate(:battle) leaves it in form 0, so the ice cube
# never breaks: the holder is immune to every physical move for the whole battle.
# As in the official games, the ability now does nothing on any other species.
#
# Eiscue itself: form_calibrate ends with update_ability, and the Randomizer in :random mode caches
# the rolled ability per species *and form*. Switching form mid-battle then rolls a new ability, so
# an Eiscue that randomly got Ice Face could lose it the moment its ice cube breaks. The ability
# held before the form switch is restored right after it (same fix as 151 Gulp Missile).
module Battle
  module Effects
    class Ability
      class IceFace
        module EiscueOnly
          # @param handler [Battle::Logic::SwitchHandler]
          # @param who [PFM::PokemonBattler] Pokemon that is switched out
          # @param with [PFM::PokemonBattler] Pokemon that is switched in
          def on_switch_event(handler, who, with)
            return unless eiscue?

            super
          end

          # @param handler [Battle::Logic::DamageHandler]
          # @param hp [Integer] number of hp (damage) dealt
          # @param target [PFM::PokemonBattler]
          # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
          # @param skill [Battle::Move, nil] Potential move used
          # @return [:prevent, Integer, nil]
          def on_damage_prevention(handler, hp, target, launcher, skill)
            return unless eiscue?

            super
          end

          # @param handler [Battle::Logic::WeatherChangeHandler]
          # @param weather_type [Symbol]
          # @param last_weather [Symbol]
          def on_post_weather_change(handler, weather_type, last_weather)
            return unless eiscue?

            super
          end

          # @param handler [Battle::Logic::DamageHandler]
          # @param hp [Integer] number of hp (damage) dealt
          # @param target [PFM::PokemonBattler]
          # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
          # @param skill [Battle::Move, nil] Potential move used
          def on_post_damage_death(handler, hp, target, launcher, skill)
            return unless eiscue?

            keep_ability { super }
          end

          private

          def change_ice_face_form(reason)
            keep_ability { super }
          end

          # Tell if the holder is the only species Ice Face works for
          # @return [Boolean]
          def eiscue?
            return @target.db_symbol == :eiscue
          end

          # Restore the holder's ability after a form switch re-rolled it
          def keep_ability
            ability = @target.instance_variable_get(:@ability)
            yield
          ensure
            @target.instance_variable_set(:@ability, ability)
          end
        end
        prepend EiscueOnly
      end
    end
  end
end
