# Mining Game loot table, edited without touching PSDK's list
# (pokemonsdk/scripts/4 Systems/801 Mining Game/1 GameData/001 MiningGame.rb):
# - removes every *_shard and *_plate item, the Heart Scale and the Odd Keystone
# - adds the 4 Gen 8 fossils (sprites in graphics/interface/mining_game/items)
module GameData
  module MiningGame
    DATA_ITEM.delete_if { |db_symbol, _| db_symbol.to_s.end_with?('_shard', '_plate') }
    DATA_ITEM.delete(:heart_scale)
    DATA_ITEM.delete(:odd_keystone)

    register_item(:fossilized_bird, 7, [[o,x,x,x,x],[x,x,x,x,x],[x,x,x,x,x],[o,x,x,x,x]], 3)
    register_item(:fossilized_fish, 7, [[x,x,x,x,x],[x,x,x,x,x],[x,x,x,x,x]], 3)
    register_item(:fossilized_drake, 7, [[o,x,x,x,x],[x,x,x,x,x],[x,x,x,x,x],[x,x,x,x,o]], 3)
    register_item(:fossilized_dino, 7, [[x,x,x,x,o],[x,x,x,x,x],[x,x,x,x,x],[o,x,x,x,x]], 3)
  end
end

# PSDK draws the irons with the items' total chance (GameData::MiningGame.total_chance) instead of the
# irons' one. It went unnoticed while the items' total (211) was above the irons' total (140): a draw
# past 140 was simply redrawn. With the loot table above the items' total falls below 140, so the last
# iron of the list (t_tetrimino, 120..139) was drawn much less often, or never.
module PFM
  class MiningGame
    class GridHandler
      module FixIronDraw
        private

        def randomize_irons
          arr = []
          data = GameData::MiningGame::DATA_IRON
          rng_iron = Random::MINING_GAME_OBSTACLES
          chance_range = 0...GameData::MiningGame.iron_total_chance

          until arr.size == @nb_irons
            nb = rng_iron.rand(chance_range)
            count = 0
            data.each do |key, iron|
              count += iron[:probability]
              next unless nb < count

              break arr.push(**iron, symbol: key)
            end
          end
          return arr
        end
      end
      prepend FixIronDraw
    end
  end
end
