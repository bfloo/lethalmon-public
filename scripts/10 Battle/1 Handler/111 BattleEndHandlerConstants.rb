module Battle
  class Logic
    class BattleEndHandler < ChangeHandlerBase
      remove_const :GrassItem
      remove_const :CaveItem
      remove_const :WaterItem
      remove_const :CommonItem
      # List of Items (ID) got with Pickup on Grass
      # @author Nuri Yuri
      GrassItem = [
        %i[oran_berry pecha_berry sitrus_berry  chesto_berry  rawst_berry  cheri_berry  poke_ball  repel  leppa_berry  nugget],  
        %i[pecha_berry  sitrus_berry  chesto_berry  rawst_berry  cheri_berry    poke_ball   repel  leppa_berry   nugget   leaf_stone],
        %i[sitrus_berry   super_potion   revive   full_heal    great_ball   super_repel  leppa_berry   nugget   leaf_stone   hyper_potion],  
        %i[super_potion   revive   full_heal    great_ball   super_repel  leppa_berry   nugget   leaf_stone   hyper_potion   ether],
        %i[revive   full_heal    ultra_ball   super_repel  leppa_berry   nugget   leaf_stone   hyper_potion   ether  iron_ball],
        %i[full_heal    ultra_ball   super_repel  leppa_berry   revive   leaf_stone   max_potion   ether  iron_ball  prism_scale],
        %i[ultra_ball   super_repel  leppa_berry   revive   leaf_stone   max_potion   heart_scale  iron_ball  prism_scale   elixir],  
        %i[ max_repel  leppa_berry   revive   leaf_stone   max_potion   heart_scale   rare_candy   sun_stone   elixir  prism_scale], 
        %i[leppa_berry   revive    ultra_ball   max_potion   heart_scale   rare_candy   sun_stone   elixir  prism_scale  leftovers],
        %i[ revive    ultra_ball   full_restore   heart_scale   rare_candy   sun_stone   elixir   pp_up  leftovers  prism_scale],
        %i[  ultra_ball   full_restore   heart_scale   rare_candy   sun_stone   elixir   pp_up  leftovers   pp_max  prism_scale]
      ]
      # List of Items (ID) got with Pickup in Cave
      # @author Nuri Yuri
      CaveItem = [
        %i[ potion   antidote   super_potion    revive   full_heal    great_ball   repel    nugget],
        %i[ antidote    poke_ball   super_potion   revive   full_heal    great_ball   repel    nugget   fire_stone],
        %i[  poke_ball   super_potion   revive   full_heal    great_ball   super_repel    nugget   fire_stone   hyper_potion],
        %i[ super_potion   revive   full_heal    great_ball   max_repel    nugget   fire_stone   hyper_potion   ether],
        %i[ revive   full_heal    ultra_ball   max_repel    nugget   fire_stone   hyper_potion   ether  iron_ball],
        %i[ full_heal    ultra_ball   max_repel    revive   fire_stone   max_potion   ether  iron_ball  prism_scale],  
        %i[  ultra_ball   max_repel    revive   fire_stone   max_potion   heart_scale  iron_ball  prism_scale   elixir],  
        %i[ max_repel    revive   fire_stone   max_potion   heart_scale   rare_candy   sun_stone   elixir  prism_scale],  
        %i[  revive    ultra_ball   max_potion   heart_scale   rare_candy   sun_stone   elixir  prism_scale  leftovers], 
        %i[ revive    ultra_ball   full_restore   heart_scale   rare_candy   sun_stone   elixir   pp_up  leftovers  prism_scale],  
        %i[  ultra_ball   full_restore   heart_scale   rare_candy   sun_stone   elixir   pp_up  leftovers   pp_max  prism_scale]
      ]
      # List of Items (ID) got with Pickup on Water
      # @author Nuri Yuri
      WaterItem = [
        %i[ potion   antidote   super_potion    revive   full_heal    great_ball   repel    nugget],  
        %i[ antidote    poke_ball   super_potion   revive   full_heal    great_ball   repel    nugget   water_stone],
        %i[  poke_ball   super_potion   revive   full_heal    great_ball   super_repel    nugget   water_stone   hyper_potion],
        %i[ super_potion   revive   full_heal    great_ball   max_repel    nugget   water_stone   hyper_potion   ether],
        %i[ revive   full_heal    ultra_ball   max_repel    nugget   water_stone   hyper_potion   ether  iron_ball],
        %i[ full_heal    ultra_ball   max_repel    revive   water_stone   max_potion   ether  iron_ball  prism_scale],
        %i[  ultra_ball   max_repel    revive   water_stone   max_potion   heart_scale  iron_ball  prism_scale   elixir],
        %i[ max_repel    revive   water_stone   max_potion   heart_scale   rare_candy   sun_stone   elixir  prism_scale],
        %i[  revive    ultra_ball   max_potion   heart_scale   rare_candy   sun_stone   elixir  prism_scale  leftovers],
        %i[ revive    ultra_ball   full_restore   heart_scale   rare_candy   sun_stone   elixir   pp_up  leftovers  prism_scale],
        %i[  ultra_ball   full_restore   heart_scale   rare_candy   sun_stone   elixir   pp_up  leftovers   pp_max  prism_scale]
      ]
      # List of Items (ID) got with Pickup on common tiles
      # @author Nuri Yuri
      CommonItem = [
        %i[ potion   antidote   super_potion    revive   full_heal    great_ball   repel    nugget],
        %i[ antidote    poke_ball   super_potion   revive   full_heal    great_ball   repel    nugget   thunder_stone],
        %i[  poke_ball   super_potion   revive   full_heal    great_ball   super_repel    nugget   thunder_stone   hyper_potion],  
        %i[ super_potion   revive   full_heal    great_ball   max_repel    nugget   thunder_stone   hyper_potion   ether],  
        %i[ revive   full_heal    ultra_ball   max_repel    nugget   thunder_stone   hyper_potion   ether  iron_ball],  
        %i[ full_heal    ultra_ball   max_repel    revive   thunder_stone   max_potion   ether  iron_ball  prism_scale],  
        %i[  ultra_ball   max_repel    revive   thunder_stone   max_potion   heart_scale  iron_ball  prism_scale   elixir],  
        %i[ max_repel    revive   thunder_stone   max_potion   heart_scale   rare_candy   sun_stone   elixir  prism_scale],  
        %i[  revive    ultra_ball   max_potion   heart_scale   rare_candy   sun_stone   elixir  prism_scale  leftovers],  
        %i[ revive    ultra_ball   full_restore   heart_scale   rare_candy   sun_stone   elixir   pp_up  leftovers  prism_scale],  
        %i[  ultra_ball   full_restore   heart_scale   rare_candy   sun_stone   elixir   pp_up  leftovers   pp_max  prism_scale]
      ]
    end
  end
end

module Battle
  class Logic
    # Handler responsive of handling the end of the battle
    class BattleEndHandler < ChangeHandlerBase
      # Handle the pickup event
      # @param players_creatures [Array<PFM::PokemonBattler>]
      def handle_pickup_event(players_creatures)
        players_creatures.each do |pokemon|
          next unless pokemon.original.ability_db_symbol == :pickup && pokemon.item_holding == 0 && logic.generic_rng.rand(100) < 10
          next unless logic.battle_result == 0
          next if pokemon.original.egg?

          pokemon.item_holding = data_item(pickup_item(pokemon.original)).id
        end
      end
    end
  end
end
