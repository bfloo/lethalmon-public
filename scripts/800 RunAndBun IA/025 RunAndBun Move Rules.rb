module Battle
  module AI
    class RunAndBun < Base
      # Blocks below run through instance_exec on the AI: self is the RunAndBun instance.
      # They are registered by db_symbol (or by a dedicated be_method) because PSDK shares be_methods between moves.

      # Damaging trapping moves (s_bind, and Whirlpool moved to s_whirlpool by 10 Battle/2 Moves/119)
      RunAndBunMoveScore.register(:s_bind, :s_whirlpool, kind: :bonus_unrolled) { |_move, _user, _target| ai_chance?(20) ? 8 : 6 }

      # Speed reduction moves: bonus only when the move is not the highest damaging move
      RunAndBunMoveScore.register(:icy_wind, :electroweb, :rock_tomb, :mud_shot, :low_sweep, kind: :bonus_unless_best) do |move, user, target|
        score = rnb_stat_drop_immune?(target) || ai_faster?(user, target) ? 5 : 6
        score += 1 if @scene.battle_info.vs_type > 1 && %i[icy_wind electroweb].include?(move.db_symbol)
        score
      end

      # Atk / SpAtk reduction moves with guaranteed effect
      RunAndBunMoveScore.register(:trop_kick, :lunge, :breaking_swipe, kind: :bonus_unless_best) do |move, _user, target|
        score = !rnb_stat_drop_immune?(target) && target.moveset.any?(&:physical?) ? 6 : 5
        score + (@scene.battle_info.vs_type > 1 && !move.one_target? ? 1 : 0)
      end
      RunAndBunMoveScore.register(:skitter_smack, :mystical_fire, :spirit_break, :snarl, :struggle_bug, kind: :bonus_unless_best) do |move, _user, target|
        score = !rnb_stat_drop_immune?(target) && target.moveset.any?(&:special?) ? 6 : 5
        score + (@scene.battle_info.vs_type > 1 && !move.one_target? ? 1 : 0)
      end

      # -2 SpDef guaranteed: +6 whether it is the highest damaging move or not
      RunAndBunMoveScore.register(:acid_spray, kind: :bonus) { |_move, _user, _target| 6 }

      RunAndBunMoveScore.register(:s_future_sight, kind: :bonus_unrolled) do |_move, user, target|
        ai_faster?(user, target) && ko_possible?(target, user) ? 8 : 6
      end

      RunAndBunMoveScore.register(:s_relic_song, kind: :bonus_unrolled) do |_move, user, _target|
        user.db_symbol == :meloetta && user.form == 1 ? RNB_NEVER : 10
      end

      RunAndBunMoveScore.register(:s_sucker_punch, kind: :bonus) do |_move, user, _target|
        user.last_successful_move_is?(:sucker_punch) && ai_chance?(50) ? RNB_NEVER : 0
      end

      RunAndBunMoveScore.register(:s_pursuit, kind: :bonus) do |move, user, target|
        score = ai_damage_estimate(move, user, target).to_i >= target.total_hp ? 10 : 0
        if score.zero?
          score = 10 if target.total_hp_rate < 0.2
          score = 8 if score.zero? && target.total_hp_rate < 0.4 && ai_chance?(50)
        end
        score + (ai_faster?(user, target) ? 3 : 0)
      end

      RunAndBunMoveScore.register(:s_fell_stinger, kind: :total) do |move, user, target|
        next unless user.atk_stage < 6 && ai_damage_estimate(move, user, target).to_i >= target.total_hp

        if ai_faster?(user, target, move)
          ai_chance?(20) ? 23 : 21
        else
          ai_chance?(20) ? 17 : 15
        end
      end

      RunAndBunMoveScore.register(:s_rollout, kind: :total) { |_move, _user, _target| 7 }

      RunAndBunMoveScore.register(:s_explosion, :misty_explosion, kind: :total) do |move, user, target|
        next RNB_NEVER if move.type_modifier(user, target).zero?

        user_alive = rnb_alive_count(user)
        foe_alive = rnb_alive_count(target)
        next RNB_NEVER if user_alive == 1 && foe_alive > 1

        hp_rate = user.total_hp_rate
        score = if hp_rate < 0.1 then 10
                elsif hp_rate < 0.33 then ai_chance?(70) ? 8 : 0
                elsif hp_rate < 0.66 then ai_chance?(50) ? 7 : 0
                else ai_chance?(5) ? 7 : 0
                end
        user_alive == 1 && foe_alive == 1 ? score - 1 : score
      end

      RunAndBunMoveScore.register(:s_final_gambit, kind: :total) do |_move, user, target|
        if ai_faster?(user, target) && user.hp > target.total_hp
          8
        elsif ai_faster?(user, target) && ko_possible?(target, user)
          7
        else
          6
        end
      end

      RunAndBunMoveScore.register(:meteor_beam, kind: :total) { |_move, user, _target| user.hold_item?(:power_herb) ? 9 : RNB_NEVER }

      # Fake Out: only works on the first turn out
      RunAndBunMoveScore.register(:s_fake_out, kind: :total) do |_move, user, target|
        next RNB_NEVER unless first_turn_out?(user)

        target.has_ability?(:shield_dust) || target.has_ability?(:inner_focus) ? nil : 9
      end

      # Desecration: bonus when the target is low on HP (<= 50 %: +4, <= 33 %: +6) and +2 if it can heal
      RunAndBunMoveScore.register(:s_desecration, kind: :bonus) do |_move, _user, target|
        score = if target.total_hp_rate <= 1.0 / 3.0 then 6
                elsif target.total_hp_rate <= 0.5 then 4
                else 0
                end
        score + (target.moveset.any? { |candidate| %i[s_heal s_heal_weather].include?(candidate.be_method) } ? 2 : 0)
      end

      RunAndBunMoveScore.register(:earthquake, :magnitude, kind: :bonus) do |move, user, _target|
        partner = @scene.logic.allies_of(user).find(&:alive?)
        next 0 unless partner
        next 2 if !partner.grounded? || (partner.effects.has?(:magnet_rise) && ai_faster?(partner, user))
        next 0 if move.type_modifier(user, partner).zero?

        partner.type_fire? || partner.type_poison? || partner.type_electric? || partner.type_rock? ? -10 : -3
      end

      RunAndBunMoveScore.register(:shadow_sneak, :aqua_jet, :ice_shard, kind: :total) do |move, user, _target|
        partner = @scene.logic.allies_of(user).find(&:alive?)
        partner && partner.hold_item?(:weakness_policy) && move.type_modifier(user, partner) > 1 ? 12 : nil
      end

      # Contrary: stat dropping moves are scored as setup moves unless they kill / are the highest damage move
      RunAndBunMoveScore.register(:overheat, :leaf_storm, :superpower, kind: :total) do |move, user, target|
        next unless user.has_ability?(:contrary)

        damage = ai_damage_estimate(move, user, target)
        next if damage.nil? || damage >= target.total_hp || highest_damage_move?(move, user, target, damage)

        opponent = opponent_for(user, target)
        move.db_symbol == :superpower ? rnb_split_setup_score(user, opponent, :physical) : special_setup_score(user, opponent)
      end

      private

      def rnb_stat_drop_immune?(target)
        target.has_ability?(:contrary) || target.has_ability?(:clear_body) || target.has_ability?(:white_smoke)
      end

      def rnb_alive_count(pokemon)
        @scene.logic.all_battlers.count { |battler| battler.bank == pokemon.bank && battler.party_id == pokemon.party_id && battler.alive? }
      end
    end
  end
end
