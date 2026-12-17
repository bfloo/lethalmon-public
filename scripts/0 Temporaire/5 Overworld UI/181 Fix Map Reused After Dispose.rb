# GamePlay::Base#initialize stores @__last_scene = $scene: a Battle::Scene built from the map (setup_start_battle,
# call_battle_wild...) points back to that Scene_Map. The map then ends (main_end -> dispose -> message_dispose,
# @message_window = nil) while the battle runs. A battle that stops without battle_end (so without
# return_to_last_scene and its Scene_Map.new) leaves $scene on itself, and GamePlay::Base#main sends the game back
# to @__last_scene: the disposed map. Its main runs again (new spriteset, the player walks normally), but it has no
# message window anymore: the first message (an item ball, an NPC...) raises ScriptError "This interface has no
# MessageWindow" and closes the game (Android 1.7.3, 5 - Montagne map 31 event 22, save with
# $game_temp.in_battle still true and battle_turn 1).
#
# Fix: a Scene_Map started again after being disposed gets a new message window, and a battle that never reached
# battle_end no longer leaves in_battle on.
module FixMapReusedAfterDispose
  private

  def main_begin
    unless @message_window
      log_error('Scene_Map started again after its dispose: message window recreated')
      message_initialize(false, 20_000, [])
      $game_temp.in_battle = false
    end
    super
  end
end

Scene_Map.prepend(FixMapReusedAfterDispose)
