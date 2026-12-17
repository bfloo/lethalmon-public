module Battle
  module AI
    # Additive AI inspired by the Run & Bun decision rules.
    class RunAndBun < Base
      # AI level the Run & Bun AI is registered on
      LEVEL = 8
      RNB_NEVER = -20
      RNB_INEFFECTIVE = -5
      RNB_STATUS_BASE = 6
      RNB_ITEM_SCORE = 50

      def trigger
        @rnb_damage_cache = {}
        @rnb_roll_rng = nil
        super
      ensure
        @rnb_damage_cache = nil
        @rnb_roll_rng = nil
      end

      private

      def init_capability
        super
        @can_see_effectiveness = true
        @can_see_power = true
        @can_see_move_kind = true
        @can_mega_evolve = true
        @can_switch = true
        @can_use_item = true
        @can_heal = true
        @can_choose_target = true
        @can_read_opponent_movepool = true
      end

      def battle_action_for(pokemon)
        actions = usable_moves(pokemon).map { |move| move_action_for(move, pokemon) }.compact
        move_heuristics = actions.map(&:first)
        mega = mega_evolve_action_for(pokemon) if @can_mega_evolve
        actions.concat(clean_switch_actions(switch_actions_for(pokemon, move_heuristics))) if @can_switch
        actions.concat(item_actions_for(pokemon, move_heuristics)) if @can_use_item
        debug_process_actions(actions) if respond_to?(:debug_process_actions)
        final_action = actions.compact.shuffle(random: @scene.logic.generic_rng).max_by(&:first)&.last
        if final_action.is_a?(Actions::Item) && !ARGV.include?('ai_sim')
          pokemon.bag.remove_item(final_action.item_wrapper.item.db_symbol, 1)
        end
        mega = nil if final_action.is_a?(Actions::Switch)
        mega ? [mega, final_action] : final_action
      end

      def move_action_for(move, pokemon)
        action_class = (effect = pokemon.effects.get(&:force_next_move?)) ? effect.action_class : Actions::Attack
        targets = filter_targets(move.battler_targets(pokemon, @scene.logic), pokemon, move)
        actions = targets.map do |target|
          [move_heuristic(move, pokemon, target), action_class.new(@scene, move, pokemon, target.bank, target.position)]
        end
        return nil if actions.empty?

        actions = group_move_action(actions) unless move.one_target?
        actions.shuffle(random: @scene.logic.generic_rng).max_by(&:first)
      end

      def group_move_action(actions)
        return [] if actions.empty?

        score = actions.sum(&:first).fdiv(actions.length)
        [[score, actions.first.last]]
      end

      def ai_chance?(percent)
        @scene.logic.generic_rng.rand(100) < percent
      end
    end
  end
end