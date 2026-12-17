module Battle
  module AI
    class RunAndBun < Base
      RNB_BOOSTING_ITEMS = %i[guard_spec dire_hit x_attack x_defense x_speed x_accuracy x_sp_atk x_sp_def]

      private

      def item_actions_for(pokemon, _move_heuristics)
        return [] if pokemon.dead? || pokemon.effects.has?(:embargo)
        actions = RNB_BOOSTING_ITEMS.filter_map do |item|
          next unless pokemon.bag.contain_item?(item)
          wrapper = PFM::ItemDescriptor.actions(item)
          next unless wrapper.on_creature_choice(pokemon, @scene)
          wrapper.bind(@scene, pokemon)
          [RNB_ITEM_SCORE, Actions::Item.new(@scene, wrapper, pokemon.bag, pokemon)]
        end
        actions.concat(healing_item_actions_for(pokemon)) if @can_heal && pokemon.total_hp_rate <= @heal_threshold
        actions.concat(status_item_actions_for(pokemon)) if @can_heal && pokemon.status != 0
        actions
      end

      def healing_item_actions_for(pokemon)
        HEALING_ITEMS.filter_map do |item|
          next unless pokemon.bag.contain_item?(item)
          wrapper = PFM::ItemDescriptor.actions(item)
          wrapper.bind(@scene, pokemon)
          [RNB_ITEM_SCORE, Actions::Item.new(@scene, wrapper, pokemon.bag, pokemon)]
        end
      end

      def status_item_actions_for(pokemon)
        items = if pokemon.burn? || pokemon.poisoned? || pokemon.toxic?
                  BURN_HEAL_ITEMS | POISON_HEAL_ITEMS
                elsif pokemon.paralyzed?
                  PARALYZE_HEAL_ITEMS
                elsif pokemon.frozen?
                  FREEZE_HEAL_ITEMS
                elsif pokemon.asleep?
                  WAKE_UP_ITEMS
                else
                  []
                end
        items.filter_map do |item|
          next unless pokemon.bag.contain_item?(item)
          wrapper = PFM::ItemDescriptor.actions(item)
          wrapper.bind(@scene, pokemon)
          [RNB_ITEM_SCORE, Actions::Item.new(@scene, wrapper, pokemon.bag, pokemon)]
        end
      end
    end
  end
end