module Battle
  module AI
    class RunAndBun < Base
      private

      # RNG used while probing a move. It never touches the battle RNG objects.
      class ProbeRng
        def initialize(value)
          @value = value
        end

        def rand(range = nil)
          return @value unless range
          return [@value, range - 1].min if range.is_a?(Integer)

          @value.clamp(range.begin, range.end)
        end
      end

      # Estimate the damage of a move without side effect on the battle state
      # @param roll [Symbol] :random (85~100 %, drawn from a private copy of the generic RNG), :min or :max
      # @param cache [Boolean] false to bypass the per-trigger cache (when the battlers were temporarily modified)
      def ai_damage_estimate(move, user, target, roll: :random, cache: true)
        return nil if move.status?
        return 0 if move.type_modifier(user, target).zero?

        cache_key = [move.object_id, user.object_id, target.object_id, roll]
        return @rnb_damage_cache[cache_key] if cache && @rnb_damage_cache&.key?(cache_key)

        result = rnb_target_ignores_move?(move, user, target) ? 0 : probe_move_damage(move, user, target, roll)
        @rnb_damage_cache[cache_key] = result if cache && @rnb_damage_cache && !result.nil?
        result
      end

      # Damage preventions that absorb the hit instead of making the target immune to the move
      DAMAGE_SHIELDS = %i[substitute disguise ice_face].freeze

      # Does `target` ignore the move (Volt Absorb, Flash Fire, Wonder Guard, Lightning Rod partner, primal weather...)?
      # The engine hooks are evaluated silently, with the definitive type of the move (Normalize, Refrigerate...) and the
      # abilities of the user (Mold Breaker...)
      def rnb_target_ignores_move?(move, user, target)
        handler = move.logic.damage_handler
        reason = handler.instance_variable_get(:@reason)
        SilentProbe.run do
          move.with_definitive_type(user, target) do
            move.logic.each_effects(user, target).any? { |effect| rnb_effect_blocks_move?(effect, move, user, target, handler) }
          end
        end
      ensure
        handler&.instance_variable_set(:@reason, reason)
      end

      # A semi-invulnerable target is not immune: it may land before the move is used
      def rnb_effect_blocks_move?(effect, move, user, target, handler)
        return false if effect.out_of_reach?
        return true if effect.on_move_ability_immunity(user, target, move)
        return true if effect.on_move_prevention_target(user, target, move) == true
        return false if rnb_damage_shield?(effect)

        effect.on_damage_prevention(handler, 0, target, user, move) == :prevent
      end

      def rnb_damage_shield?(effect)
        DAMAGE_SHIELDS.include?(effect.name) || (effect.respond_to?(:db_symbol) && DAMAGE_SHIELDS.include?(effect.db_symbol))
      end

      def probe_move_damage(move, user, target, roll)
        damage_rng_value = case roll
                           when :min then Battle::Move::R_RANGE.begin
                           when :max then Battle::Move::R_RANGE.end
                           else rnb_roll_rng.rand(Battle::Move::R_RANGE)
                           end
        logic = move.logic
        move_state = move.instance_variables.to_h { |name| [name, move.instance_variable_get(name)] }
        rng_state = %i[@move_damage_rng @move_critical_rng @generic_rng].to_h do |name|
          [name, logic.instance_variable_get(name)]
        end
        simulating = logic.simulating_move_choice
        begin
          # Gems and type-resisting berries are not consumed while previewing (999 AI/050 Gems.rb, 051 TypeResistingBerry.rb)
          logic.simulating_move_choice = true
          logic.instance_variable_set(:@move_damage_rng, ProbeRng.new(damage_rng_value))
          logic.instance_variable_set(:@move_critical_rng, ProbeRng.new(99_999))
          logic.instance_variable_set(:@generic_rng, ProbeRng.new(0))
          side_effect_free_damages(move).call(user, target)
        ensure
          logic.simulating_move_choice = simulating
          move.instance_variables.each { |name| move.remove_instance_variable(name) unless move_state.key?(name) }
          move_state.each { |name, value| move.instance_variable_set(name, value) }
          rng_state.each { |name, value| logic.instance_variable_set(name, value) }
        end
      end

      # damages overrides that change the battle state after computing the damage
      # (Fling / Natural Gift consume the user's item, Incinerate burns the target's item)
      SIDE_EFFECT_DAMAGES_OWNERS = [Battle::Move::Mechanics::ItemBased, Battle::Move::Incinerate].freeze

      # The move's damages method, skipping the overrides listed in SIDE_EFFECT_DAMAGES_OWNERS
      # @return [Method]
      def side_effect_free_damages(move)
        damages = move.method(:damages)
        damages = damages.super_method while SIDE_EFFECT_DAMAGES_OWNERS.include?(damages.owner)
        damages
      end

      # Private copy of the generic RNG: rolls are independent per move but never consume the battle RNG
      def rnb_roll_rng
        @rnb_roll_rng ||= @scene.logic.generic_rng.dup
      end

      # Every kill / survival / "how much life is left" question reads total_hp and total_hp_rate:
      # a Boss also counts its reserve bars, anything else gets plain hp and hp_rate back.
      def can_ko?(move, user, target)
        damage = ai_damage_estimate(move, user, target)
        damage && damage >= target.total_hp
      end

      # Best damage `user` can inflict to `target` with its usable moves
      def incoming_damage_for(user, target, cache: true)
        usable_moves(user).reject(&:status?).filter_map { |move| ai_damage_estimate(move, user, target, cache: cache) }.max || 0
      end

      # Can `attacker` KO `defender` (ignoring Sturdy / Focus Sash)?
      def ko_possible?(attacker, defender)
        incoming_damage_for(attacker, defender) >= defender.total_hp
      end

      # Can `attacker` KO `defender` (taking an active Sturdy / Focus Sash into account)?
      def ko_threatened?(attacker, defender)
        return false if defender.hp == defender.max_hp && (defender.has_ability?(:sturdy) || defender.hold_item?(:focus_sash))

        ko_possible?(attacker, defender)
      end

      # Is `user` faster than `target`? Speed ties are favorable to the AI (Run & Bun rule).
      # @param move [Battle::Move, nil] when given, a priority move is considered faster
      def ai_faster?(user, target, move = nil)
        return true if move && move.priority(user) > 0
        return false if move && move.priority(user) < 0

        speed_comparison = user.spd <=> target.spd
        @scene.logic.terrain_effects.has?(:trick_room) ? speed_comparison <= 0 : speed_comparison >= 0
      end
    end
  end
end
