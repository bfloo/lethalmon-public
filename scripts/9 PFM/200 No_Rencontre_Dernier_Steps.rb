module PFM
  class GameState
    # Update section to detect if a wild battle must start
    # @note this methods calls common event 1 if a battle must start
    def battle_starting_update
      return if cant_process_event_tasks?
      return if @dungeon_steps == $game_variables[996] - 1
      return if @dungeon_steps == 0
      return if @dungeon_steps == $game_variables[996]

      if !$game_system.encounter_disabled && !$game_system.map_interpreter.running? && @wild_battle.group_encounter_detected?
        $game_system.map_interpreter.launch_common_event(1)
      end
    end
  end
end