module PFM
  class Daycare
    # Fusion variant used by the custom Fusion UI (scripts/14 Fusion/1 UI, 2 GamePlay):
    # the player picks the inherited moves directly on screen instead of the auto-computed
    # pool + one-by-one Move Reminder loop used by PFM::Daycare#fusion (999 Fusion.rb).
    module FusionUIBridge
      # @param pokemon_to_keep [PFM::Pokemon]
      # @param pokemon_to_merge [PFM::Pokemon]
      # @param chosen_moves [Array<Symbol>] db_symbols to teach the fused Pokemon (max 4)
      # @return [PFM::Pokemon]
      def fusion_with_chosen_moves(pokemon_to_keep, pokemon_to_merge, chosen_moves)
        fused_pokemon = PFM::Pokemon.generate_from_hash(
          id: pokemon_to_keep.db_symbol,
          level: pokemon_to_keep.level,
          form: pokemon_to_keep.form,
          nature: pokemon_to_keep.nature_id,
          shiny: inherit_shiny(pokemon_to_keep, pokemon_to_merge),
          stats: inherit_best_ivs(pokemon_to_keep, pokemon_to_merge),
          bonus: keep_evs(pokemon_to_keep)
        )

        inherit_ability(fused_pokemon, pokemon_to_keep)

        fused_pokemon.skills_set.clear
        chosen_moves.first(4).each { |db_symbol| fused_pokemon.learn_skill(db_symbol) }

        return_held_items(pokemon_to_keep, pokemon_to_merge)

        return fused_pokemon
      end

      private

      # Give the held items of both parents back to the player instead of losing them in the fusion
      # @param pokemon_to_keep [PFM::Pokemon]
      # @param pokemon_to_merge [PFM::Pokemon]
      def return_held_items(pokemon_to_keep, pokemon_to_merge)
        [pokemon_to_keep, pokemon_to_merge].each do |pokemon|
          next unless pokemon.item_holding.positive?

          $bag.add_item(pokemon.item_db_symbol)
        end
      end
    end
    prepend FusionUIBridge
  end
end
