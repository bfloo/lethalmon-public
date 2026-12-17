module Battle
  class Logic
    class DamageHandler
      module BossZVCriticalFrame
        # ZVBattleMessages records "was this hit critical?" in a frame pushed by its own damage_change and
        # drain wrappers, and reads it back when it builds the hit popups. The boss plugin's damage_change
        # and drain hand a Boss over to damage_change_boss / drain_boss without ever calling super, so that
        # frame is never pushed for a Boss and every hit on one reads as non-critical. Push it ourselves.
        # @param hp [Integer] number of hp (damage) dealt
        # @param target [PFM::PokemonBattler]
        # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
        # @param skill [Battle::Move, nil] Potential move used
        # @param messages [Proc] messages shown right before the post processing
        def damage_change_boss(hp, target, launcher = nil, skill = nil, &messages)
          zv_critical_frame(skill) { super(hp, target, launcher, skill, &messages) }
        end

        # @param hp_factor [Integer] The division factor of HP to drain.
        # @param target [PFM::PokemonBattler] The target that gets HP drained.
        # @param launcher [PFM::PokemonBattler] The launcher of a draining move/effect.
        # @param skill [Battle::Move, nil] The potential move used.
        # @param hp_overwrite [Integer, nil] The number of HP drained by the move, if provided.
        # @param drain_factor [Integer] The division factor of HP drained.
        # @param messages [Proc] The messages shown right before the post-processing.
        def drain_boss(hp_factor, target, launcher, skill = nil, hp_overwrite: nil, drain_factor: 1, &messages)
          zv_critical_frame(skill) do
            super(hp_factor, target, launcher, skill, hp_overwrite: hp_overwrite, drain_factor: drain_factor, &messages)
          end
        end

        private

        # Run a block with the critical-hit frame ZVBattleMessages expects, mirroring its own wrappers.
        # No-op when the plugin is absent.
        # @param skill [Battle::Move, nil]
        def zv_critical_frame(skill)
          return yield unless @logic.respond_to?(:zv_battle_msg_internal)

          @logic.zv_battle_msg_internal.critical_hits << [skill&.critical_hit?]
          begin
            return yield
          ensure
            @logic.zv_battle_msg_internal.critical_hits.pop
          end
        end
      end

      prepend BossZVCriticalFrame
    end
  end

  class Visual
    module BossZVPopups
      # The Boss gauge owns its own timeline and never goes through create_hp_animation_handler, the seam
      # where ZVBattleMessages hangs its damage numbers and its hit popups, so a hit that breaks a bar shows
      # none of them. Rebuild the same batch here and run it alongside the gauge, waited on like the engine
      # waits on its handler, so a bar-breaking hit reads like any other hit.
      # @param target [PFM::PokemonBattler]
      # @param path [PFM::BossHPPath] path the HP take across the bars
      # @param effectiveness [Float, nil] effectiveness of the hit, nil when it carries no impact feedback
      # @param messages [Proc] messages shown once the gauge has settled
      def show_boss_hp_animation(target, path, effectiveness = nil, &messages)
        popups = create_zv_boss_popups(target, path, effectiveness)
        return super unless popups

        lock do
          wait_for_animation
          show_info_bar(target)
          play_hit_feedback(target, effectiveness)
          animation = BossHPAnimation.new(self, target, path)
          [animation, popups].each(&:start)
          scene_update_proc { [animation, popups].each(&:update) } until animation.done? && popups.done?
          messages&.call
          show_kos([target])
        end
      end

      private

      # Build the ZVBattleMessages popup batch for a Boss gauge move, nil when there is nothing to show.
      # Mirrors the guard and the critical-hit read of the plugin's own create_hp_animation_handler hook.
      # @param target [PFM::PokemonBattler]
      # @param path [PFM::BossHPPath]
      # @param effectiveness [Float, nil]
      # @return [Yuki::Animation::AnimationMixin, nil]
      def create_zv_boss_popups(target, path, effectiveness)
        return nil unless defined?(ZVBattleMsg::HPRelatedBatchAnimation)
        return nil unless @scene.logic.respond_to?(:zv_battle_msg_internal)

        config = Configs.zv_battle_msg
        return nil unless config.replace_effectiveness || config.replace_critical_hit || config.damage_numbers.enable

        critical = @scene.logic.zv_battle_msg_internal.critical_hits.last&.shift
        batch = ZVBattleMsg::HPRelatedBatchAnimation.new(@scene)
        return batch.create_animation(target, zv_hp_delta(path), effectiveness: effectiveness, critical: critical)
      end

      # Signed HP the path actually moves, the number ZVBattleMessages prints (negative for damage).
      # Every boundary crossing parks the gauge on 1 instead of 0, so the legs add up one HP short per
      # crossing; add those back to land on the amount the damage handler really applied.
      # @param path [PFM::BossHPPath]
      # @return [Integer]
      def zv_hp_delta(path)
        moved = path.segments.sum { |from, to| to - from }

        return moved + (path.descending? ? -path.crossings : path.crossings)
      end
    end

    prepend BossZVPopups
  end
end
