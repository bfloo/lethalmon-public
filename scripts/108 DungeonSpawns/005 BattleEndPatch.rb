module Battle
  class Logic
    class BattleEndHandler
      # Retire le Pokémon apparu à la fin de son combat
      module DungeonSpawnsResult
        def process
          super
          DungeonSpawns.resolve_battle(logic)
        end
      end

      prepend DungeonSpawnsResult
    end
  end
end
