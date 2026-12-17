module Battle
  module Effects
    class Item
      class TerrainSeeds < Item
        # Function processing the effect of the item
        # @param handler [Battle::Logic::FTerrainChangeHandler]
        def use_item_effect(handler)
          handler.scene.visual.show_item(@target)
          handler.logic.stat_change_handler.stat_change_with_process(ITEM_DATA[@target.battle_item_db_symbol][:stat], 1, @target)
          handler.logic.item_change_handler.change_item(:none, true, @target)
        end
      end
    end
  end
end
