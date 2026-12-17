module Battle
  module AI
    class RunAndBun < Base
      public

      # Choose the replacement after a faint without random tie-breaking.
      def request_switch(who)
        target = @scene.logic.foes_of(who).find(&:alive?)
        candidates = (party - [who] - @scene.logic.allies_of(who)).select(&:alive?)
        return candidates.first unless target

        scored_actions = candidates.map do |candidate|
          score = switch_in_score(candidate, target)
          [score, Actions::Switch.new(@scene, who, candidate)]
        end
        scored_actions = clean_switch_actions(scored_actions)
        return nil if scored_actions.empty?

        best_score = scored_actions.map(&:first).max
        best_action = scored_actions.find { |score, _action| score == best_score }
        Debug::AiWindow.append(self, scored_actions) if defined?(Debug::AiWindow)
        best_action.last.with
      end

      private

      def switch_in_score(candidate, target)
        candidate_damage = best_switch_in_damage(candidate, target)
        target_damage = incoming_damage_for(target, candidate)
        candidate_damage_percent = candidate_damage.to_f / target.total_max_hp
        target_damage_percent = target_damage.to_f / candidate.total_max_hp
        candidate_ohko = candidate_damage >= target.total_hp
        candidate_faster = candidate.spd >= target.spd
        candidate_is_ohko = target_damage >= candidate.total_hp

        return 5 if candidate_faster && candidate_ohko
        return 4 if !candidate_faster && candidate_ohko && !candidate_is_ohko
        return 3 if candidate_faster && candidate_damage_percent > target_damage_percent
        return -1 if !candidate_faster && candidate_is_ohko
        return 2 if !candidate_faster && candidate_damage_percent > target_damage_percent
        return 1 if candidate_faster

        0
      end

      def best_switch_in_damage(candidate, target)
        usable_moves(candidate).reject(&:status?).filter_map do |move|
          ai_damage_estimate(move, candidate, target)
        end.max || 0
      end

      # Voluntary switch (singles only). The replacement follows the post-KO switch-in score,
      # excluding Pokemon that fail the survival condition.
      def switch_actions_for(pokemon, move_heuristics)
        return [] unless @scene.battle_info.vs_type == 1
        return [] unless @scene.logic.switch_handler.can_switch?(pokemon)
        return [] unless pokemon.total_hp_rate > 0.5
        return [] unless move_heuristics.any? && move_heuristics.all? { |score| score <= RNB_INEFFECTIVE }
        return [] unless ai_chance?(50)

        foe = @scene.logic.foes_of(pokemon).find(&:alive?)
        candidates = (party - [pokemon] - @scene.logic.allies_of(pokemon)).select(&:alive?)
        candidates = candidates.select { |candidate| switch_survives_condition?(candidate, foe) } if foe
        candidates.map { |candidate| [foe ? switch_in_score(candidate, foe) : 0, Actions::Switch.new(@scene, pokemon, candidate)] }
      end

      # Faster than the foe and not OHKO'd, or slower and not 2HKO'd
      def switch_survives_condition?(candidate, foe)
        incoming_damage = incoming_damage_for(foe, candidate)
        return incoming_damage < candidate.total_hp if candidate.spd >= foe.spd

        incoming_damage * 2 < candidate.total_hp
      end
    end
  end
end
