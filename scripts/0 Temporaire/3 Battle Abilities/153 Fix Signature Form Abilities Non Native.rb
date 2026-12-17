# Form-changing signature abilities only work for their own species, which keeps them while
# switching forms.
#
# These abilities drive their holder's form through form_calibrate(reason), but never check who
# holds them. With the Randomizer handing them to any species:
# - Shields Down: a holder in form 0 is treated as "shields up", so it is immune to every status
#   for the whole battle (the shields never drop).
# - Power Construct: once under 50% HP, a holder that is not in form 3 shows the ability and the
#   "Complete Forme" message at the end of every turn.
# - Hunger Switch: when the holder faints, it is forced to form 0, so a regional form fainting in
#   battle loses its form for good (the battler is copied back to the party at the end of battle).
# - Tera Shift: on every switch-in, the holder's ability slot is forced to 0, so it loses Tera Shift
#   and takes another ability, which also stays after the battle.
# - Zen Mode, Schooling, Battle Bond, Stance Change, Zero to Hero, Forecast, Flower Gift: the
#   ability banner and form switch animation play for nothing, and species that do have a
#   FORM_CALIBRATE entry pick up the wrong form (Greninja turns into Ash-Greninja through Zen Mode,
#   Mimikyu loses its disguise, Morpeko turns Hangry, Terapagos goes Terastal...).
# - Disguise is already banned from the Randomizer pool, but is covered too for safety.
# As in the official games, their hooks now do nothing on any other species. Flower Gift's stat
# boost for the team in sunshine (atk_modifier/dfs_modifier) is not a hook and is left untouched.
#
# Native holders: form_calibrate ends with update_ability, and the Randomizer in :random mode caches
# the rolled ability per species *and form*, so switching form mid-battle rolls a new ability. The
# ability held before the hook ran is restored after it (same fix as 151 Gulp Missile / 152 Ice
# Face). Tera Shift is excluded: it deliberately swaps Terapagos to Tera Shell.
#
# The hooks these abilities use are guarded by name (HOOKS), not by scanning the class at load
# time: scripts/10 Battle reopens Stance Change later and adds on_switch_event, which a scan would
# miss. Every guarded hook exists as a no-op returning nil on EffectBase, so super is always safe.
# The guard looks up the species from self.class, so Schooling and Shields Down (subclasses of Zen
# Mode) are checked against their own species when they go through Zen Mode's guarded hooks.
module Battle
  module Effects
    class Ability
      module SignatureFormGuard
        # Species allowed for each ability
        # @return [Hash{Class => Array<Symbol>}]
        SPECIES = {
          ZenMode => %i[darmanitan],
          Schooling => %i[wishiwashi],
          ShieldsDown => %i[minior],
          HungerSwitch => %i[morpeko],
          TeraShift => %i[terapagos],
          ZeroToHero => %i[palafin],
          PowerConstruct => %i[zygarde],
          StanceChange => %i[aegislash],
          BattleBond => %i[greninja],
          Forecast => %i[castform],
          FlowerGift => %i[cherrim],
          Disguise => %i[mimikyu]
        }
        # Abilities that change their holder's ability on purpose
        # @return [Array<Class>]
        CHANGES_ABILITY = [TeraShift]
        # Hooks used by these abilities
        # @return [Array<Symbol>]
        HOOKS = %i[on_switch_event on_end_turn_event on_post_damage_death on_damage_prevention
                   on_status_prevention on_move_prevention_user on_post_weather_change
                   on_weather_effects_disabled_change on_pre_ability_change]

        HOOKS.each do |name|
          define_method(name) do |*args, &block|
            return unless SPECIES.fetch(self.class, []).include?(@target.db_symbol)
            return super(*args, &block) if CHANGES_ABILITY.include?(self.class)

            ability = @target.instance_variable_get(:@ability)
            begin
              super(*args, &block)
            ensure
              @target.instance_variable_set(:@ability, ability)
            end
          end
        end
      end

      SignatureFormGuard::SPECIES.each_key { |klass| klass.prepend(SignatureFormGuard) }
    end
  end
end
