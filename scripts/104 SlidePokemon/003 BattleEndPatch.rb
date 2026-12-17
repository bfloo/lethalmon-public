module Battle
  class Logic
    class BattleEndHandler
      # Libère le slot du Pokémon affronté en fin de Battle::Scene, avant que la
      # map ne reprenne et que le contact ne re-déclenche le combat.
      module SlidePokemonResult
        def process
          super
          SlidePokemon.resolve_pending_result(logic)
        end
      end

      prepend SlidePokemonResult
    end
  end
end
