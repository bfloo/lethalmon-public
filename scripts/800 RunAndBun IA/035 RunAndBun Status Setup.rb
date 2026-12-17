module Battle
  module AI
    class RunAndBun < Base
      # Blocks below run through instance_exec on the AI: self is the RunAndBun instance.

      # --- Hazards -------------------------------------------------------------------------------------------------
      RunAndBunMoveScore.register(:stealth_rock, :spikes, :toxic_spikes) do |move, user, target|
        foe = opponent_for(user, target)
        score = (first_turn_out?(user) ? 8 : 6) + (ai_chance?(75) ? 1 : 0)
        score -= 1 if %i[spikes toxic_spikes].include?(move.db_symbol) && @scene.logic.bank_effects[foe.bank].has?(move.db_symbol)
        score
      end

      RunAndBunMoveScore.register(:sticky_web) do |_move, user, _target|
        base = first_turn_out?(user) ? 9 : 6
        ai_chance?(75) ? base + 3 : base
      end

      # --- Protection ----------------------------------------------------------------------------------------------
      RunAndBunMoveScore.register(:s_protect) { |move, user, target| protect_score(move, user, target) }

      # --- Items ---------------------------------------------------------------------------------------------------
      RunAndBunMoveScore.register(:fling) do |move, user, _target|
        next unless user.hold_item?(:salac_berry)

        partner = @scene.logic.allies_of(user).find(&:alive?)
        partner&.hold_item?(:weakness_policy) && move.type_modifier(user, partner) > 1 ? 12 : 9
      end

      RunAndBunMoveScore.register(:role_play) do |_move, user, _target|
        abilities = %i[huge_power pure_power protean tough_claws]
        partner = @scene.logic.allies_of(user).find { |ally| ally.alive? && abilities.any? { |ability| ally.has_ability?(ability) } }
        partner && abilities.none? { |ability| user.has_ability?(ability) } ? 9 : RNB_NEVER
      end

      RunAndBunMoveScore.register(:imprison) do |_move, user, target|
        foe = opponent_for(user, target)
        foe && foe.moveset.any? { |foe_move| user.moveset.any? { |user_move| foe_move.db_symbol == user_move.db_symbol } } ? 9 : RNB_NEVER
      end

      RunAndBunMoveScore.register(:baton_pass) do |_move, user, _target|
        next RNB_NEVER if rnb_alive_count(user) <= 1

        boosted = %i[atk_stage dfe_stage ats_stage dfs_stage spd_stage].any? { |stat| user.public_send(stat) > 0 }
        user.effects.has?(:substitute) || boosted ? 14 : 0
      end

      RunAndBunMoveScore.register(:trick, :switcheroo) do |_move, user, _target|
        if %i[iron_ball lagging_tail sticky_barb].any? { |item| user.hold_item?(item) }
          7
        elsif %i[toxic_orb flame_orb black_sludge].any? { |item| user.hold_item?(item) }
          ai_chance?(50) ? 7 : 6
        else
          5
        end
      end

      # --- Field / support -----------------------------------------------------------------------------------------
      RunAndBunMoveScore.register(:tailwind) { |_move, user, _target| field_speed_disadvantage?(user) ? 9 : 5 }

      RunAndBunMoveScore.register(:trick_room) do |_move, user, _target|
        next RNB_NEVER if @scene.logic.terrain_effects.has?(:trick_room)

        field_speed_disadvantage?(user) ? 10 : 5
      end

      RunAndBunMoveScore.register(:helping_hand, :follow_me) do |move, user, _target|
        partner = @scene.logic.allies_of(user).find(&:alive?)
        next RNB_NEVER unless partner
        next RNB_NEVER if partner.moveset.none? { |partner_move| !partner_move.status? }
        next RNB_NEVER if partner.last_successful_move_is?(move.db_symbol)

        6
      end

      RunAndBunMoveScore.register(:s_terrain) do |move, user, _target|
        next RNB_NEVER if @scene.logic.field_terrain_effect.db_symbol == move.db_symbol

        user.hold_item?(:terrain_extender) ? 9 : 8
      end

      RunAndBunMoveScore.register(:reflect, :light_screen) do |move, user, target|
        foe = opponent_for(user, target)
        has_category = foe && foe.moveset.any? { |candidate| move.db_symbol == :reflect ? candidate.physical? : candidate.special? }
        score = 6
        score += 1 if has_category && user.hold_item?(:light_clay)
        score += 1 if has_category && ai_chance?(50)
        score
      end

      RunAndBunMoveScore.register(:substitute) do |_move, user, target|
        foe = opponent_for(user, target)
        # The cost is paid on the current bar: a Boss on a low bar would fail it whatever its reserve
        next RNB_NEVER if user.total_hp_rate <= 0.5 || user.hp <= user.max_hp / 4 || foe&.has_ability?(:infiltrator)

        score = 6
        score += 2 if foe&.asleep?
        score += 2 if foe&.effects&.has?(:leech_seed_mark) && ai_faster?(user, foe)
        score -= 1 if ai_chance?(50)
        score -= 8 if foe && foe.moveset.any?(&:sound_attack?)
        score
      end

      RunAndBunMoveScore.register(:memento) do |_move, user, _target|
        next RNB_NEVER if rnb_alive_count(user) <= 1

        if user.total_hp_rate < 0.1 then 16
        elsif user.total_hp_rate < 0.33 then ai_chance?(70) ? 14 : 6
        elsif user.total_hp_rate < 0.66 then ai_chance?(50) ? 13 : 6
        else ai_chance?(5) ? 13 : 6
        end
      end

      # --- Status moves --------------------------------------------------------------------------------------------
      RunAndBunMoveScore.register(:thunder_wave, :stun_spore, :glare) do |_move, user, target|
        faster_after_para = target.spd > user.spd && target.spd / 4.0 < user.spd
        punisher = user.moveset.any? { |candidate| candidate.db_symbol == :hex || candidate.status_effects.any? { |effect| effect.status == :flinch } }
        score = faster_after_para || punisher || target.confused? || target.effects.has?(:attract) ? 8 : 7
        ai_chance?(50) ? score - 1 : score
      end

      RunAndBunMoveScore.register(:will_o_wisp) do |_move, user, target|
        next RNB_NEVER if target.type_fire?

        score = 6
        if ai_chance?(37)
          score += 1 if target.moveset.any? { |candidate| !candidate.status? && candidate.physical? }
          score += 1 if rnb_hex_user?(user)
        end
        score
      end

      RunAndBunMoveScore.register(:yawn, :dark_void, :grass_whistle, :sing, :sleep_powder, :spore, :hypnosis, :lovely_kiss) do |_move, user, target|
        score = 6
        if ai_chance?(25) && !ai_can_kill?(user, target)
          can_sleep = target.status == 0
          has_drain = %i[dream_eater nightmare].any? { |name| user.moveset.any? { |candidate| candidate.db_symbol == name } }
          no_counter = target.moveset.none? { |candidate| %i[snore sleep_talk].include?(candidate.db_symbol) }
          score += 1 if can_sleep
          score += 1 if can_sleep && has_drain && no_counter
          score += 1 if rnb_hex_user?(user)
        end
        score
      end

      RunAndBunMoveScore.register(:toxic, :poison_powder, :poison_gas) do |_move, user, target|
        score = 6
        if ai_chance?(38) && !ai_can_kill?(user, target) && target.status == 0 && target.total_hp_rate > 0.2 && !target.type_poison? && !target.type_steel?
          booster = user.has_ability?(:merciless) || user.moveset.any? { |candidate| %i[hex venom_drench venoshock].include?(candidate.db_symbol) }
          score += 2 if booster && target.moveset.none? { |candidate| !candidate.status? }
        end
        score
      end

      RunAndBunMoveScore.register(:focus_energy, :laser_focus) do |_move, user, target|
        foe = opponent_for(user, target)
        next RNB_NEVER if foe && (foe.has_ability?(:shell_armor) || foe.has_ability?(:battle_armor))

        booster = user.has_ability?(:super_luck) || user.has_ability?(:sniper) || user.hold_item?(:scope_lens) ||
                  user.moveset.any? { |candidate| !candidate.status? && candidate.critical_rate > 0 }
        booster ? 7 : 6
      end

      RunAndBunMoveScore.register(:coaching) do |_move, user, _target|
        partner = @scene.logic.allies_of(user).find(&:alive?)
        next RNB_NEVER unless @scene.battle_info.vs_type > 1 && partner && !partner.has_ability?(:contrary)

        score = 6
        score += 1 - partner.atk_stage if partner.atk_stage < 2
        score += 1 - partner.dfe_stage if partner.dfe_stage < 2
        score + (ai_chance?(80) ? 1 : 0)
      end

      RunAndBunMoveScore.register(:taunt) do |_move, user, target|
        trick_room_user = target.moveset.any? { |candidate| candidate.be_method == :s_trick_room } && !@scene.logic.terrain_effects.has?(:trick_room)
        veil_breaker = target.moveset.any? { |candidate| candidate.db_symbol == :defog } &&
                       @scene.logic.bank_effects[target.bank].has?(:aurora_veil) && ai_faster?(user, target)
        trick_room_user || veil_breaker ? 9 : 5
      end

      RunAndBunMoveScore.register(:encore) do |_move, user, target|
        next RNB_NEVER if target.effects.has?(:encore) || first_turn_out?(target)

        if ai_faster?(user, target)
          target.move_history.last&.move&.status? ? 7 : 6
        else
          ai_chance?(50) ? 6 : 5
        end
      end

      RunAndBunMoveScore.register(:counter, :mirror_coat) do |move, user, target|
        category = move.db_symbol == :counter ? :physical? : :special?
        damaging = target.moveset.reject(&:status?)
        only_category = damaging.any? && damaging.all?(&category)
        can_ko = ko_possible?(target, user)
        sturdy = user.hp == user.max_hp && (user.has_ability?(:sturdy) || user.hold_item?(:focus_sash))
        next RNB_NEVER if can_ko && !sturdy

        score = 6
        score += 2 if can_ko && sturdy && only_category
        score += 2 if !can_ko && only_category && ai_chance?(80)
        score -= 1 if ai_faster?(user, target) && ai_chance?(25)
        score -= 1 if target.moveset.any?(&:status?) && ai_chance?(25)
        score
      end

      RunAndBunMoveScore.register(:destiny_bond) do |_move, user, target|
        foe = opponent_for(user, target)
        if ai_faster?(user, foe)
          ko_possible?(foe, user) && ai_chance?(81) ? 7 : 6
        else
          ai_chance?(50) ? 5 : 6
        end
      end

      # --- Recovery ------------------------------------------------------------------------------------------------
      RunAndBunMoveScore.register(
        :recover, :slack_off, :heal_order, :milk_drink, :soft_boiled, :roost, :strength_sap,
        :morning_sun, :synthesis, :moonlight, :rest
      ) { |move, user, target| recovery_score(move, user, opponent_for(user, target)) }

      # --- Setup ---------------------------------------------------------------------------------------------------
      SETUP_GATED = %i[
        power_up_punch swords_dance howl stuff_cheeks barrier acid_armor iron_defense cotton_guard charge_beam tail_glow
        nasty_plot cosmic_power bulk_up calm_mind dragon_dance coil hone_claws quiver_dance shift_gear shell_smash growth
        work_up curse no_retreat
      ].freeze
      UNAWARE_EXEMPT_SETUP = %i[power_up_punch swords_dance howl].freeze

      RunAndBunMoveScore.register(
        :dragon_dance, :shift_gear, :swords_dance, :howl, :sharpen, :meditate, :hone_claws, :power_up_punch, :charge_beam, :growth
      ) do |move, user, target|
        foe = opponent_for(user, target)
        setup_gate(move, user, foe) || offensive_setup_score(user, foe)
      end

      RunAndBunMoveScore.register(:curse) do |move, user, target|
        next if user.type_ghost?

        foe = opponent_for(user, target)
        setup_gate(move, user, foe) || offensive_setup_score(user, foe)
      end

      RunAndBunMoveScore.register(:acid_armor, :barrier, :cotton_guard, :harden, :iron_defense, :stockpile, :cosmic_power, :stuff_cheeks) do |move, user, target|
        foe = opponent_for(user, target)
        setup_gate(move, user, foe) || defensive_setup_score(move, user, foe)
      end

      RunAndBunMoveScore.register(:coil, :bulk_up, :no_retreat) do |move, user, target|
        foe = opponent_for(user, target)
        setup_gate(move, user, foe) || rnb_split_setup_score(user, foe, :physical, move)
      end

      RunAndBunMoveScore.register(:calm_mind, :quiver_dance) do |move, user, target|
        foe = opponent_for(user, target)
        setup_gate(move, user, foe) || rnb_split_setup_score(user, foe, :special, move)
      end

      RunAndBunMoveScore.register(:tail_glow, :nasty_plot, :work_up) do |move, user, target|
        foe = opponent_for(user, target)
        setup_gate(move, user, foe) || special_setup_score(user, foe)
      end

      RunAndBunMoveScore.register(:shell_smash) do |move, user, target|
        foe = opponent_for(user, target)
        gate = setup_gate(move, user, foe)
        next gate if gate
        next RNB_NEVER if user.atk_stage >= 1 || user.ats_stage >= 6

        shell_smash_score(user, foe)
      end

      RunAndBunMoveScore.register(:belly_drum) do |_move, user, target|
        foe = opponent_for(user, target)
        # The cost is paid on the current bar (the move fails at half of it or less), the reserve bars stay
        next RNB_NEVER if user.hp_rate <= 0.5 || user.atk_stage >= 6
        next 9 if rnb_incapacitated?(foe)

        remaining = user.hp - user.max_hp / 2
        remaining += user.max_hp / 4 if user.hold_item?(:sitrus_berry) && remaining <= user.max_hp / 2
        remaining += user.total_hp - user.hp
        incoming_damage_for(foe, user) >= remaining ? 4 : 8
      end

      RunAndBunMoveScore.register(:agility, :rock_polish, :autotomize) do |_move, user, target|
        ai_faster?(user, opponent_for(user, target)) ? RNB_NEVER : 7
      end

      private

      def first_turn_out?(pokemon)
        pokemon.last_sent_turn == $game_temp.battle_turn
      end

      def rnb_hex_user?(user)
        ([user] + @scene.logic.allies_of(user)).any? { |battler| battler.alive? && battler.moveset.any? { |candidate| candidate.db_symbol == :hex } }
      end

      # Damage the Pokemon will take at the end of the turn (status, curse, leech seed)
      def rnb_secondary_damage(pokemon)
        damage = 0
        damage += pokemon.max_hp / 16 if pokemon.burn?
        damage += pokemon.max_hp / 8 if pokemon.poisoned? || pokemon.toxic?
        damage += pokemon.max_hp / 4 if pokemon.effects.has?(:curse)
        damage += pokemon.max_hp / 8 if pokemon.effects.has?(:leech_seed_mark)
        damage
      end

      def protect_score(move, user, target)
        foe = opponent_for(user, target)
        recent = user.successful_move_history.last(2).map(&:db_symbol)
        return RNB_NEVER if recent == [move.db_symbol, move.db_symbol]
        return RNB_NEVER if recent.last == move.db_symbol && ai_chance?(50)
        return RNB_NEVER if rnb_secondary_damage(user) >= user.total_hp

        score = 6
        score -= 2 if rnb_afflicted?(user)
        score += 1 if foe && rnb_afflicted?(foe)
        score -= 1 if first_turn_out?(user) && @scene.battle_info.vs_type == 1
        score
      end

      # True if the AI Pokemon (or its partner) is slower than a foe on the field
      def field_speed_disadvantage?(user)
        foes = @scene.logic.foes_of(user).select(&:alive?)
        team = [user] + @scene.logic.allies_of(user).select(&:alive?)
        team.any? { |ally| foes.any? { |foe| foe.spd > ally.spd } }
      end

      def opponent_for(user, target)
        return target if target && target.respond_to?(:bank) && target.bank != user.bank

        @scene.logic.foes_of(user).find(&:alive?) || target
      end

      # Setup prerequisites shared by the setup family. Returns RNB_NEVER or nil.
      def setup_gate(move, user, foe)
        return nil unless SETUP_GATED.include?(move.db_symbol)
        return RNB_NEVER if ko_threatened?(foe, user)
        return RNB_NEVER if foe.has_ability?(:unaware) && !UNAWARE_EXEMPT_SETUP.include?(move.db_symbol)

        nil
      end

      def rnb_slower_and_2hko?(user, foe)
        !ai_faster?(user, foe) && incoming_damage_for(foe, user) * 2 >= user.total_hp
      end

      def offensive_setup_score(user, foe)
        score = 6
        score += 3 if rnb_incapacitated?(foe)
        score -= 5 if rnb_slower_and_2hko?(user, foe)
        score
      end

      def defensive_setup_score(move, user, foe)
        score = 6
        score -= 5 if rnb_slower_and_2hko?(user, foe)
        if ai_chance?(95)
          score += 2 if rnb_incapacitated?(foe)
          score += 2 if %i[cosmic_power stockpile].include?(move&.db_symbol) && (user.dfe_stage < 2 || user.dfs_stage < 2)
        end
        score
      end

      # Tail Glow, Nasty Plot, Work Up
      def special_setup_score(user, foe)
        score = 6
        if rnb_incapacitated?(foe)
          score += 3
        elsif incoming_damage_for(foe, user) * 3 < user.total_hp
          score += 1
          score += 1 if ai_faster?(user, foe)
        end
        score -= 5 if rnb_slower_and_2hko?(user, foe)
        score -= 1 if user.ats_stage >= 2
        score
      end

      # Coil / Bulk Up / No Retreat (physical) and Calm Mind / Quiver Dance (special)
      def rnb_split_setup_score(user, foe, split, move = nil)
        same = split == :physical ? :physical? : :special?
        other = split == :physical ? :special? : :physical?
        attacks = foe.moveset.reject(&:status?)
        defensive = attacks.any?(&same) && attacks.none?(&other)
        defensive ? defensive_setup_score(move, user, foe) : offensive_setup_score(user, foe)
      end

      def shell_smash_score(user, foe)
        score = 6
        score += 3 if rnb_incapacitated?(foe)
        drops = ai_faster?(user, foe) && !user.hold_item?(:white_herb)
        dfe_stage = user.dfe_stage
        dfs_stage = user.dfs_stage
        begin
          if drops
            user.dfe_stage = dfe_stage - 1
            user.dfs_stage = dfs_stage - 1
          end
          score += incoming_damage_for(foe, user, cache: false) >= user.total_hp ? -2 : 2
        ensure
          user.dfe_stage = dfe_stage
          user.dfs_stage = dfs_stage
        end
        score
      end

      def recovery_score(move, user, foe)
        return RNB_NEVER if user.total_hp_rate >= 1.0
        return RNB_NEVER if move.db_symbol == :rest && user.asleep?
        return -6 if user.total_hp_rate >= 0.85 && move.db_symbol != :rest
        return RNB_NEVER unless foe

        case move.db_symbol
        when :morning_sun, :synthesis, :moonlight
          return 7 if @scene.logic.weather_effect.global_sunny? && should_recover?(user, foe, 0.67)

          should_recover?(user, foe, 0.5) ? 7 : 5
        when :rest
          return 5 unless should_recover?(user, foe, 1.0)

          rest_cures_sleep?(user) ? 8 : 7
        else
          should_recover?(user, foe, 0.5) ? 7 : 5
        end
      end

      def rest_cures_sleep?(user)
        user.hold_item?(:lum_berry) || user.hold_item?(:chesto_berry) ||
          user.moveset.any? { |candidate| %i[sleep_talk snore].include?(candidate.db_symbol) } ||
          user.has_ability?(:shed_skin) || user.has_ability?(:early_bird) ||
          (user.has_ability?(:hydration) && @scene.logic.weather_effect.global_rain?)
      end

      def should_recover?(user, foe, rate)
        return false if user.toxic?

        healing = user.max_hp * rate
        incoming = incoming_damage_for(foe, user)
        return false if incoming >= healing

        if ai_faster?(user, foe)
          return incoming < [user.total_hp + healing, user.total_max_hp].min if incoming >= user.total_hp
          return ai_chance?(50) if user.total_hp_rate < 0.66 && user.total_hp_rate >= 0.4

          user.total_hp_rate < 0.4
        else
          return true if user.total_hp_rate < 0.5
          return ai_chance?(75) if user.total_hp_rate < 0.7

          false
        end
      end
    end
  end
end
