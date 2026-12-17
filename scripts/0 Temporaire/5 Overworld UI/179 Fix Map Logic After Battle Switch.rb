# Scene_Map#update_map_logic updates, in this order, $game_map (events and parallel processes), the map
# interpreter and $game_player. A parallel process can start a battle from $game_map.update: roaming
# Pokemon (16 RoamingPokemon), slide spawns (104 SlidePokemon), DJ28 spawns (108 DungeonSpawns) call
# setup_start_battle, which sets $scene = Battle::Scene right away. The rest of the method still ran:
# if that frame was the last frame of a player step, $game_player.update fired :end_step, whose tasks
# think they are on the map. The dungeon step counter could then end the exploration and show its
# message through $scene.display_message, i.e. on the Battle::Scene whose graphics are not created yet
# (main_begin) -> Visual#update on @weather nil (aggressive Sharpedo on map 88).
# The repel, poison and hatch tasks also call $scene.delay_display_call, which Battle::Scene lacks.
#
# Fix: once the scene has switched, the rest of the map logic waits for the return to the map. The
# player keeps its position and finishes the step there, so :end_step runs on the Scene_Map.
# Same idea as 172 (balanced iterations of the frame), here inside a single iteration.
module FixMapLogicAfterBattleSwitch
  private

  # Update the map logic
  def update_map_logic
    # Updating game_map, interpreter & player should be done in this order (to prevent player from moving before events do something)
    $game_map.update
    return unless $scene == self

    $game_system.map_interpreter.update
    return unless $scene == self

    $game_player.update
    # Update the screen information
    $game_system.update
    $game_screen.update
  end
end

Scene_Map.prepend(FixMapLogicAfterBattleSwitch)
