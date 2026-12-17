module PFM
  class Wild_Battle
    module RandomPokemon
      private

      # Select the creatures that will be in the battle, then randomize them
      # @note The selection itself stays the game's one (scripts/6 WildBattle/300 Rework_Repousse.rb).
      #   This module must load before scripts/52 Fishing so the fishing rewards apply to the randomized creature.
      # @param group [Studio::Group] the descriptor of the Wild group
      # @param creature_to_select [Array<Array(PFM::Pokemon, Float)>] list of Pokemon to select with their rates
      # @return [Array<PFM::Pokemon>]
      def select_creature(group, creature_to_select)
        creatures = super
        randomizer = PFM.game_state.randomizer
        return creatures unless randomizer.wild_pokemon.enabled?

        return creatures.map { |creature| randomizer.randomize_pokemon(randomizer.wild_pokemon, creature) }
      end
    end
  end
end

PFM::Wild_Battle.prepend(PFM::Wild_Battle::RandomPokemon)

# call_battle_wild (events, handle_wild_fight…) is randomized when the battle is built, like every other battle
# prepared by the game: see BattleInfo#add_party in 020 ScriptedEncounters.rb (keeps the shiny state, unlike the
# plugin's former Interpreter::CallWild)
