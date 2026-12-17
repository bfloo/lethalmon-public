module Battle
  module AI
    class RunAndBun < Base
      # Moves whose damage is not rolled normally: never the "highest damaging move" (be_methods and db_symbols)
      NON_ROLLED_MOVES = %i[
        s_explosion s_final_gambit s_relic_song s_rollout s_future_sight s_bind s_whirlpool
        explosion self_destruct misty_explosion final_gambit relic_song rollout meteor_beam future_sight
      ].freeze
      KILL_BONUS_ABILITIES = %i[moxie beast_boost chilling_neigh grim_neigh].freeze

      private

      def move_heuristic(move, user, target)
        return RNB_NEVER if !move.status? && target != user && target.bank == user.bank
        return RNB_NEVER if move.status? && status_move_useless?(move, user, target)

        entry = RunAndBunMoveScore.entry_for(move)
        special = entry && instance_exec(move, user, target, &entry.block)
        if entry && %i[status total].include?(entry.kind)
          return special unless special.nil?

          entry = nil
        end
        return RNB_STATUS_BASE if move.status?
        return RNB_NEVER if special == RNB_NEVER

        offensive_move_score(move, user, target, ai_damage_estimate(move, user, target), entry&.kind, special.to_i)
      end

      # Common scoring of a damaging move (highest damage, kill, critical, priority)
      def offensive_move_score(move, user, target, damage, kind = nil, bonus = 0)
        return RNB_NEVER if damage.nil? || damage <= 0

        kill = damage >= target.total_hp
        highest = kind != :bonus_unrolled && !non_rolled_move?(move) && highest_damage_move?(move, user, target, damage)
        score = highest ? (ai_chance?(20) ? 8 : 6) : 0
        score += bonus unless kind == :bonus_unless_best && highest
        if kill
          score += ai_faster?(user, target, move) ? 6 : 3
          score += 1 if KILL_BONUS_ABILITIES.any? { |ability| user.has_ability?(ability) }
        end
        score += 1 if move.critical_rate > 0 && move.type_modifier(user, target) > 1 && ai_chance?(50)
        score += 11 if move.priority(user) > 0 && !ai_faster?(user, target) && ko_possible?(target, user)
        score
      end

      def non_rolled_move?(move)
        NON_ROLLED_MOVES.include?(move.db_symbol) || NON_ROLLED_MOVES.include?(move.be_method)
      end

      # The highest damaging move (rolled moves only); every move that kills is a "highest damaging move"
      def highest_damage_move?(move, user, target, damage)
        return true if damage >= target.total_hp

        best_damage = usable_moves(user).reject(&:status?).filter_map do |candidate|
          next if non_rolled_move?(candidate)

          ai_damage_estimate(candidate, user, target)
        end.max
        best_damage.nil? || damage >= best_damage
      end

      # Can the best damaging move of `user` kill `target`?
      def ai_can_kill?(user, target)
        ko_possible?(user, target)
      end

      # Generic "useless move" check (already active effect, status that cannot apply, immunity...)
      def status_move_useless?(move, user, target)
        return true if unstackable_effect_active?(move_heuristic_object(move), user, target)
        return true if %i[reflect light_screen aurora_veil].include?(move.db_symbol) && @scene.logic.bank_effects[user.bank].has?(move.db_symbol)
        return true if move.db_symbol == :aurora_veil && !@scene.logic.weather_effect.global_snowing?
        return true if move.be_method == :s_substitute && user.effects.has?(:substitute)
        return false if target == user

        return true if move.type_modifier(user, target).zero?
        return false unless move.status_effects.any?

        move.status_effects.all? do |move_status|
          next target.confused? if move_status.status == :confusion
          next false if move_status.status == :flinch

          target.status?
        end
      end

      # Is the unstackable effect of the move already active? Read directly instead of calling heuristic.compute,
      # which would also run the modules prepended on MoveHeuristicBase for the other AI levels (999 AI)
      # and draw from the battle damage RNG.
      def unstackable_effect_active?(heuristic, user, target)
        case heuristic
        when MoveHeuristicBase::FocusEnergy
          Battle::Move::FocusEnergy::UNSTACKABLE_EFFECTS.any? { |effect| target.effects.has?(effect) }
        when MoveHeuristicBase::SelfEffectBase
          user.effects.has?(heuristic.effect_symbol)
        when MoveHeuristicBase::UnstackableEffectBase
          target.effects.has?(heuristic.effect_symbol)
        when MoveHeuristicBase::Spikes
          @scene.logic.bank_effects[target.bank].get(heuristic.effect_symbol)&.max_power? || false
        when MoveHeuristicBase::UnstackableBankEffectBase
          @scene.logic.bank_effects[target.bank].has?(heuristic.effect_symbol)
        else
          false
        end
      end

      def rnb_afflicted?(pokemon)
        pokemon.poisoned? || pokemon.toxic? || pokemon.burn? ||
          %i[curse attract perish_song leech_seed_mark drowsiness].any? { |effect| pokemon.effects.has?(effect) }
      end

      def rnb_incapacitated?(pokemon)
        pokemon.asleep? || pokemon.frozen? || pokemon.has_ability?(:truant)
      end
    end
  end
end
