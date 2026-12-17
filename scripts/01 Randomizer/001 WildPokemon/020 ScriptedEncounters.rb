module PFM
  class Randomizer
    # Replacement of a wild Pokemon prepared by the game (bosses, Roaming, DJ28 spawns, slides, event battles…). The
    # level and shiny state are kept, the EVs/IVs/nature and item are transferred and adapted (TrainerBuild), and a
    # boss keeps its frame (BossFrame)
    # @param creature [PFM::Pokemon]
    # @return [PFM::Pokemon] creature itself when the wild module is off or its species is locked (already randomized,
    #   caught, Mystery Gift…)
    def randomize_wild(creature)
      return creature unless wild_pokemon.enabled?

      replacement = randomize_pokemon(wild_pokemon, creature, creature.shiny?, !creature.shiny?)
      return creature if replacement.equal?(creature)

      TrainerBuild.transfer(creature, replacement)
      return BossFrame.transfer(creature, replacement)
    end

    # Species and form replacing a wild Pokemon, without keeping any Pokemon (ex: sprite and cry of a Roaming before
    # its battle)
    # @param species [Symbol]
    # @param form [Integer, nil] nil: form drawn as at generation
    # @return [Array(Symbol, Integer)]
    def wild_species_for(species, form)
      replacement = randomize_pokemon(wild_pokemon, PFM::Pokemon.new(species, 1, false, true, form || -1))
      return [replacement.db_symbol, replacement.form]
    end

    # Party of a trainer built in the code (Vaelis, Agents…), randomized like the Studio trainers (TrainerBuild, Mega
    # persistence), each member keeping its boss frame
    # @param party [Array<PFM::Pokemon>]
    # @return [Array<PFM::Pokemon>]
    def randomize_trainer_creatures(party)
      return party unless trainers_pokemon.enabled?

      randomized = Battle::Logic::BattleInfo.send(:randomize_trainer_party, party)
      return randomized.each_with_index.map { |creature, index| creature && BossFrame.transfer(party[index], creature) }
    end

    # Opposing party of a battle: without a trainer name it's wild (wild module), otherwise a trainer (trainers module).
    # PSDK's own roaming Pokemon stay as they are: PSDK recognizes them by identity
    # @param party [Array<PFM::Pokemon>]
    # @param trainer_name [String, nil]
    # @return [Array<PFM::Pokemon>]
    def randomize_opponents(party, trainer_name)
      return randomize_trainer_creatures(party) if trainer_name

      return party.map { |creature| creature.nil? || $wild_battle.roaming?(creature) ? creature : randomize_wild(creature) }
    end

    # What a boss keeps when it changes species: HP bars, aura (recolored to the replacement's first type), entrance
    # flare, and only the boss effects that depend neither on the species, nor the form, nor the moves
    module BossFrame
      # Boss effect classes kept, by name (the plugins defining them load after this folder). Every other effect is
      # dropped: Mega (mega_boss, mega_on_entry_boss), forms (FormChangeRegistry), Primordial Sea, respecs and moveset
      # swaps, item swaps made for one legendary… They are built for the original species and may crash on another
      # one. A new effect is dropped too until it's checked and added here
      GENERIC_EFFECTS = %w[
        Berserker Stall Dominant Analyst Opportunist Enrage Adaptive Siphon
        StatusClear StatReset LastStandSurge PermanentTrap BossCall AfterYouBond
        GravitySurge PsychicField GrassyField SpikeField ShellBurst IronFocus PowerSurge
        BeastWeb SandField RainField CycloneSwitch SheerForceOverlay
      ].to_set.freeze

      module_function

      # @param original [PFM::Pokemon] the Pokemon prepared by the game
      # @param creature [PFM::Pokemon] its replacement
      # @return [PFM::Pokemon] the replacement
      def transfer(original, creature)
        return creature if creature.equal?(original)

        creature.boss = original.boss
        creature.nb_bars_hp = original.nb_bars_hp
        creature.boss_aura = original.boss_aura.is_a?(Symbol) ? data_type(creature.type1).db_symbol : original.boss_aura
        # No writer for the entrance flare (999 Misc Plugin Fixes/004 Boss Aura Skip Flare.rb)
        creature.instance_variable_set(:@boss_flare, original.instance_variable_get(:@boss_flare))
        creature.boss_effects_db_symbols = original.boss_effects_db_symbols.select { |db_symbol| generic_effect?(db_symbol) }
        return creature
      end

      # @param db_symbol [Symbol]
      # @return [Boolean] the effect belongs to a class of GENERIC_EFFECTS
      def generic_effect?(db_symbol)
        # Battle::Effects::Boss doesn't expose its registry (db_symbol => class)
        klass = Battle::Effects::Boss.instance_variable_get(:@registered_bosses)[db_symbol]
        return !klass.nil? && GENERIC_EFFECTS.include?(klass.name.split('::').last)
      end
    end
  end
end

module Battle
  class Logic
    class BattleInfo
      # Hands the opposing party of every battle to the randomizer: event encounters, bosses, scripted battles,
      # trainers built in the code… The Pokemon already drawn (group encounters, Studio trainers, Roaming, DJ28
      # spawns…) are marked and don't change anymore
      module RandomOpponents
        def add_party(bank, party, name = nil, *args)
          randomizer = PFM.game_state&.randomizer
          return super if bank == 0 || !party.is_a?(Array) || !randomizer&.enabled?

          return super(bank, randomizer.randomize_opponents(party, name), name, *args)
        end
      end

      prepend RandomOpponents
    end
  end
end
