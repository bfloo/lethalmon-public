module Battle
  class Logic
    class DamageHandler
      private

      # Same as the plugin's handle_boss_bar_removal, but shows the bar-loss recap message
      # ("X lost a life bar!") BEFORE the bar-break effects (on_bar_break), so a custom
      # boss effect's own message/animation reads as a reaction to the recap instead of preceding it.
      # @note handle_bar_break_event dropped its `hp` parameter and handle_post_damage_events got added
      #   to the non-KO branch when the plugin moved bar-break effects off on_post_damage_death onto their
      #   own on_bar_break hook; mirror both here or this silently drifts from the plugin again.
      # @param hp [Integer] The amount of HP (damage) dealt.
      # @param target [PFM::PokemonBattler] The target Pokémon receiving the damage.
      # @param launcher [PFM::PokemonBattler, nil] The Pokémon that launched the move, if applicable.
      # @param skill [Battle::Move, nil] The move used, if applicable.
      # @param drain_factor [Integer] The division factor of HP drained.
      # @param source [:default, :drain] The source of the damage calculation.
      # @param messages [Proc] The messages shown right before the post-processing.
      def handle_boss_bar_removal(hp, target, launcher, skill, drain_factor, source, &messages)
        path = target.boss_hp_path(-hp)
        breaks = path.crossings

        @scene.visual.show_boss_hp_animation(target, path, skill&.effectiveness, &messages)

        handle_drain_effects(hp, target, launcher, skill, drain_factor) if source == :drain

        if path.knocked_out
          breaks.times { handle_bar_break_event(target, skill) }
          handle_post_damage_death_events(hp, target, launcher, skill)
          return target.ko_count += 1
        end

        # Recap message first, bar-break effects (and their own message) after.
        display_bar_loss_message(target, breaks)
        breaks.times { handle_bar_break_event(target, skill) }
        handle_post_damage_events(hp, target, launcher, skill)
      end
    end
  end
end
