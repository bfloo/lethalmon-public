module Battle
  class Logic
    # Handler responsive of handling the end of the battle
    class BattleEndHandler < ChangeHandlerBase
      # Process the battle end
      def process
        log_debug('Exiting battle process')
        @scene.message_window.blocking = true
        players_creatures = @logic.all_battlers.select(&:from_party?)
        players_creatures.concat($actors.map { |creature| PFM::PokemonBattler.new(creature, $scene) }) if players_creatures.empty?
        $game_temp.battle_can_lose = false if PFM.game_state.nuzlocke.enabled? && !$game_switches[Yuki::Sw::BT_AUTHORIZE_DEFEAT_NUZLOCKE]
        handle_battle_end_events(players_creatures)
        handle_battle_end_without_defeat_events(players_creatures) if @logic.battle_result != 2
        battlers = @logic.all_battlers.reject { |creature| creature == @scene.battle_info.caught_pokemon }
        battlers.each(&:copy_properties_back_to_original)
        $actors.each do |creature|
          next unless creature.id == 570 && creature.db_symbol == :zoroark
          creature.id = 571
        end
        handle_nuzlocke_events(players_creatures) if PFM.game_state.nuzlocke.enabled?
        handle_last_battle_end_event(players_creatures)
        unless $scene.is_a?(Yuki::SoftReset) || $scene.is_a?(Scene_Title)
          Audio.me_stop
          $game_system.bgm_restore2 unless $game_switches[147]
          $game_system.bgs_play($game_system.playing_bgs)
        end
      end

      def end_dungeon_when_lose
        if PFM.game_state.is_dungeon_finished == false
          $game_switches[Yuki::Sw::DUNGEON_FINISHED] = true
          $game_map.need_refresh = true
          Dungeon.rest_event($game_variables[999])
          PFM.game_state.is_dungeon_finished = true
          PFM.game_state.dungeon_steps = 0
          $game_variables[996] = $user_data[:pas_donjon][0]
        end
      end

      # Handle return to home or center on black out
      def handle_return_to_home_or_center
        $game_variables[Yuki::Var::NombreVie] -= 1 unless $game_switches[134]

        unless $game_temp.battle_can_lose
          player_loose_sequence
          end_dungeon_when_lose
          $wild_battle.reset
          $wild_battle.reset_encounters_history
          $game_temp.transition_processing = true
          $game_temp.player_transferring = true
          $game_map.setup($game_temp.player_new_map_id = $game_variables[Yuki::Var::E_Return_ID])
          $game_temp.player_new_x = $game_variables[Yuki::Var::E_Return_X] + Yuki::MapLinker.get_OffsetX
          $game_temp.player_new_y = $game_variables[Yuki::Var::E_Return_Y] + Yuki::MapLinker.get_OffsetY
          $game_temp.player_new_direction = 8
          $game_switches[Yuki::Sw::FM_NoReset] = true

          return $game_temp.common_event_id = 83 if $game_variables[Yuki::Var::NombreVie] < 0

          if $game_temp.trainer_battle
            $game_temp.common_event_id = 57
          else
            $game_temp.common_event_id = 60
          end
        end
      end

      # Process the loose sequence when the battle doesn't allow defeat
      def player_loose_sequence
        variables = { PFM::Text::TRNAME[0] => $trainer.name }
        @scene.message_window.stay_visible = true
        @scene.visual.lock do
          @scene.display_message(parse_text(18, 56, variables))
          @scene.display_message(parse_text(18, 59, variables))
        end
      end

      def handle_wild_seen_incrementation
        return if $game_temp.trainer_battle

        $game_variables[Yuki::Var::Total_Wild_Seen] += $game_temp.vs_type
      end

      # Handle all the battle end events (regardless of victory/defeat)
      # @param players_creatures [Array<PFM::PokemonBattler>]
      def handle_battle_end_events(players_creatures)
        handle_battle_end_switch_toggle(players_creatures)
        handle_battle_end_weather_reset(players_creatures)
        show_trainer_message(players_creatures)
        show_wild_victory(players_creatures)
        handle_form_recalibration(players_creatures)
        handle_burmy_form_generation(players_creatures)
        handle_black_out_events(players_creatures)
        handle_pokedex_update(players_creatures)
        handle_quest_update(players_creatures)
        handle_bestow_item_return(players_creatures)
        handle_sirfetched_evolution_request(players_creatures)
        handle_annihilape_evolution_request(players_creatures)
        handle_kingambit_evolution_request(players_creatures)
        handle_wild_seen_incrementation
      end
    end
  end
end
