module Battle
  class Logic
    class BattleEndHandler
      # Résout le résultat du combat roaming en fin de Battle::Scene, avant
      # que la map ne reprenne et que les triggers Player Touch ne firent.
      module RoamingResult
        def process
          super
          RoamingPokemon.resolve_pending_result(logic)
        end
      end

      prepend RoamingResult
    end
  end
end
