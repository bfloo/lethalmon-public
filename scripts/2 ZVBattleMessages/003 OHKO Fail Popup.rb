module Battle
  class Move
    module ZVBattleMsgProcedure
      # Fix: the plugin only shows the miss popup when hit_chance > 0, so an
      # OHKO move failing because of the level condition (Guillotine, Horn Drill,
      # Sheer Cold, Fissure) shows no feedback at all (zv_log_message is a no-op
      # without the external Battle Log plugin).
      def proceed_move_accuracy(user, targets)
        return super unless Configs.zv_battle_msg.replace_miss

        if bypass_accuracy?(user, targets)
          log_data('# proceed_move_accuracy: bypassed')
          return targets
        end

        return targets.select do |target|
          accuracy_dice = logic.move_accuracy_rng.rand(100)
          hit_chance = chance_of_hit(user, target)

          # rubocop:disable Layout/LineLength
          log_data("# target= #{target}, # accuracy= #{hit_chance}, value = #{accuracy_dice} (testing=#{hit_chance > 0}, failure=#{accuracy_dice >= hit_chance})")
          # rubocop:enable Layout/LineLength

          if accuracy_dice >= hit_chance
            scene.visual.zv_show_miss_animation(target)
            if hit_chance > 0
              scene.zv_log_message(parse_text_with_pokemon(19, 213, target))
            else
              scene.zv_log_message(parse_text_with_pokemon(19, 24, target))
            end
            next false
          end

          next true
        end
      end
    end
  end
end
