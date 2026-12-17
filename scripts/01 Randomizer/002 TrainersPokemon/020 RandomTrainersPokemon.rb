module Battle
  class Logic
    class BattleInfo
      module RandomTrainers
        # Add a trainer to the battle_info object, then randomize the party it just added
        # @param battle_info [BattleInfo]
        # @param bank [Integer] bank of the trainer
        # @param id_trainer [Integer] ID of the trainer in the database
        def add_trainer(battle_info, bank, id_trainer)
          result = super
          return result unless PFM.game_state.randomizer.trainers_pokemon.enabled?

          # BattleInfo#add_party keeps the party array itself, so it can be randomized in place
          party = battle_info.parties[bank].last
          party.replace(randomize_trainer_party(party))
          return result
        end

        private

        # Randomize the trainer party
        # @param party [Array<PFM::Pokemon>] the party of the trainer
        # @return [Array<PFM::Pokemon>] the randomized party
        def randomize_trainer_party(party)
          rand = PFM.game_state.randomizer.trainers_pokemon

          return party.map do |party_member|
            # On ne randomise pas les acteurs joueurs
            next party_member if party_member.nil?

            is_mega = check_mega_evolution(party_member)

            if is_mega && rand.mega_persistence
              # The replacement already holds its own Mega Stone
              next PFM::Randomizer::TrainerBuild.transfer(party_member, randomize_pokemon_mega(party_member, party_member.shiny?), keep_item: false)
            end

            next PFM::Randomizer::TrainerBuild.transfer(party_member, PFM.game_state.randomizer.randomize_pokemon(rand, party_member, party_member.shiny?))
          end
        end

        # Check if a pokemon has a mega evolution
        # @param existing_pokemon [PFM::Pokemon] the pokemon to check
        # @return [Boolean] true if the pokemon has a mega evolution, false otherwise
        def check_mega_evolution(existing_pokemon)
          return true if existing_pokemon.db_symbol == :rayquaza && existing_pokemon.skills_set.any? { |skill| skill.db_symbol == :dragon_ascent }

          existing_pokemon&.data.evolutions.find do |evolution|
            evolution.condition_data(:gemme) == existing_pokemon.item_db_symbol
          end
        end

        # Get a random pokemon that has a mega evolution
        # @param creature [PFM::Pokemon] the pokemon to be replaced
        # @param force_shiny [Boolean] if the pokemon should be forced shiny
        # @param no_shiny [Boolean] if the pokemon should not be shiny
        def randomize_pokemon_mega(creature, force_shiny = false)
          rand = PFM.game_state.randomizer.trainers_pokemon
          return creature unless rand.enabled?
          return creature if creature.randomizer_properties&.include?(:species)

          @rng = Random.new(PFM.game_state.randomizer.seed ^ creature.id ^ (creature.form << 16))

          candidates = $randomizer.find_adequate_candidates(creature).select do |species, form|
            next true if species == :rayquaza

            data_creature_form(species, form).evolutions.any? { |evolution| evolution.conditions.any? { |condition| condition[:type] == :gemme } }
          end

          # No mega available
          return $randomizer.randomize_pokemon(rand, creature, force_shiny) if candidates.empty?

          @has_mega = false
          # puts candidates.map { |species, form| "#{species} (#{form})" }.join(', ')
          new_species_symbol, new_species_form = PFM::Randomizer.sample_candidate(candidates, rand.mode == :shuffle ? @rng : Random)

          # Handle mega evolution keys (items or moves)
          item = mega_item(new_species_symbol, new_species_form)
          moves = new_species_symbol == :rayquaza ? [:dragon_ascent, 0, 0, 0] : nil

          new_pokemon = PFM::Pokemon.new(new_species_symbol, creature.level, force_shiny, false, new_species_form, {item: item, moves: moves})
          new_pokemon.randomizer_properties[:species] ||= nil
          return new_pokemon
        end

        # Get the mega stone for a species and form
        # @param species [Symbol] the species of the pokemon
        # @param form [Integer] the form of the pokemon
        # @return [Symbol, nil] the mega stone of the pokemon or nil if it doesn't need one
        def mega_item(species, form)
          return nil if species == :rayquaza

          data_creature_form(species, form).evolutions.select do |evolution|
            evolution.conditions.any? { |condition| condition[:type] == :gemme }
          end.sample(random: @rng).condition_data(:gemme)
        end
      end

      class << self
        prepend RandomTrainers
      end
    end
  end
end
