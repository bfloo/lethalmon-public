# Allow Trainer Battle to keep the OW BGM
# process method from the BattleEndHandler also need a quick change
# changes can be found in "050 BattleLoseSequence"

module Battle
  class Logic
    class BattleEndHandler
      private

      def show_trainer_defeat_message
        logic.battle_phase_exp
        unless $game_switches[147]
          defeat_bgm = scene.battle_info.defeat_bgm
          $game_system.temporary_bgm_play(defeat_bgm, position: 0) if defeat_bgm
        end
        scene.visual.show_transition_battle_end
        scene.battle_info.defeat_texts.each do |text|
          next unless text
          scene.display_message_and_wait(text)
        end
        money = scene.battle_info.total_money(logic)
        return unless money > 0
        PFM.game_state.add_money(money)
        scene.display_message_and_wait(parse_text(18, 60, PFM::Text::TRNAME[0] => $trainer.name, PFM::Text::NUMXR => money.to_s))
      end
    end
  end
end

module Battle
  class Scene
    def pre_transition
      if $game_switches[147]
        @visual.show_pre_transition
        @next_update = :transition_animation
      else
        $game_system.bgm_memorize2
        $game_system.temporary_bgm_play(@battle_info.battle_bgm, position: 0) unless ARGV.include?('ai_sim')
        Audio.bgs_stop
        @visual.show_pre_transition
        @next_update = :transition_animation
      end
    end
  end
end

module Battle
  class Logic
    class BattleInfo
      # Function that guess the defeat bgm (defeat of the enemy trainer/wild Pokemon)
      # @return [RPG::AudioFile]
      def guess_defeat_bgm
        # Battle_end_me est tout le temps assigné du coup ma Defeat BGM de Trainer par défaut passe jamais ?
        #audio_file = $game_system.battle_end_me
        #return audio_file if audio_file && !audio_file.name.empty?
        return $game_system.playing_bgm if $game_switches[147]
        return Configs.sounds.base_wild_defeat_bgm if !trainer_battle? && !Configs.sounds.base_wild_defeat_bgm.name.empty?

        return Configs.sounds.base_trainer_defeat_bgm
      end
    end
  end
end