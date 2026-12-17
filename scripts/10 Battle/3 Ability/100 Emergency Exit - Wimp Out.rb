module Battle
  module Effects
    class Ability
      # Emergency Exit / Wimp Out, aligned with the official games (Gen 7+):
      # - the holder switches out when its HP crosses from above half to half or less, on every
      #   side of every battle (the player's Pokémon in a wild battle switches out too, it never
      #   flees : the core code ended the battle as a player flee, which skipped the orb/boss
      #   events' victory/defeat branches);
      # - only a wild Pokémon flees, and only when fleeing is allowed (no BT_NoEscape, alone on
      #   its side), with the "wild flee" result (3) instead of the "player flee" one (1);
      # - no replacement available = no activation;
      # - it can trigger again later in the battle (the core latched it forever with ability_used).
      class EmergencyExit
        # Function called after damages were applied (post_damage, when target is still alive)
        # @param handler [Battle::Logic::DamageHandler]
        # @param hp [Integer] number of hp (damage) dealt
        # @param target [PFM::PokemonBattler]
        # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
        # @param skill [Battle::Move, nil] Potential move used
        def on_post_damage(handler, hp, target, launcher, skill)
          return if target != @target || launcher == target

          damage = accumulated_damage(hp, skill)
          return unless damage
          return if prevention?(handler, damage, target, launcher, skill)

          process_effect(handler, target)
        end

        # Check if anything prevents the ability from triggering
        # @param handler [Battle::Logic::DamageHandler]
        # @param hp [Integer] total damage dealt by the hit (or all the hits of a multi-hit move)
        # @param target [PFM::PokemonBattler]
        # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
        # @param skill [Battle::Move, nil] Potential move used
        # @return [Boolean]
        def prevention?(handler, hp, target, launcher, skill)
          return true if target.dead? || target.hp_rate > 0.5 || target.effects.has?(&:out_of_reach?)
          return true if (target.hp + hp) <= target.max_hp / 2
          return true if skill && (skill.force_switch? || skill.be_method == :s_sky_drop)
          return true if item_prevention?(target)
          return true if launcher&.has_ability?(:sheer_force) && launcher.ability_effect&.activated?
          return true if handler.logic.switch_request.any? { |request| request[:who] == target }

          return false
        end

        # Switch out the holder, or make it flee when it's a wild Pokémon
        # @param handler [Battle::Logic::DamageHandler]
        # @param target [PFM::PokemonBattler]
        def process_effect(handler, target)
          if wild_flee?(target)
            handler.scene.visual.show_ability(target)
            handler.scene.visual.battler_sprite(target.bank, target.position).flee_animation
            handler.scene.visual.wait_for_animation
            handler.scene.display_message_and_wait(parse_text_with_pokemon(19, 767, target))
            @logic.battle_result = 3
          elsif !wild_side?(target) && @logic.can_battler_be_replaced?(target)
            handler.scene.visual.show_ability(target)
            handler.scene.visual.wait_for_animation
            @logic.cancel_queued_attack(target)
            handler.logic.switch_request << { who: target }
          end
        end

        private

        # Add up the damage of a multi-hit move, and give the total once its last hit landed
        # @param hp [Integer] damage of the current hit
        # @param skill [Battle::Move, nil]
        # @return [Integer, nil] nil while the multi-hit move still has hits to come
        def accumulated_damage(hp, skill)
          return hp unless skill&.multi_hit?

          @damage_dealt = 0 unless @multi_hit_skill.equal?(skill)
          @multi_hit_skill = skill
          @damage_dealt += hp
          return nil unless skill.last_hit?

          @multi_hit_skill = nil
          return @damage_dealt
        end

        # Tell if the holder is a wild Pokémon (so it has no party to switch with)
        # @param target [PFM::PokemonBattler]
        # @return [Boolean]
        def wild_side?(target)
          return target.bank != 0 && !@logic.battle_info.trainer_battle?
        end

        # Tell if the holder is a wild Pokémon able to flee the battle
        # @param target [PFM::PokemonBattler]
        # @return [Boolean]
        def wild_flee?(target)
          return false unless wild_side?(target)
          return false if $game_switches[Yuki::Sw::BT_NoEscape]

          return @logic.alive_battlers_without_check(target.bank).size == 1
        end

        # Check if an item effect prevents the ability from triggering
        # @param target [PFM::PokemonBattler]
        # @return [Boolean]
        def item_prevention?(target)
          return true if target.hold_item?(:eject_button)
          return false unless target.hold_berry?(target.item_db_symbol)

          item_effect = target.item_effect
          hp_healed = item_effect.respond_to?(:hp_healed) ? item_effect.hp_healed : 0
          return (target.hp + hp_healed) > target.max_hp / 2
        end
      end
    end
  end
end
