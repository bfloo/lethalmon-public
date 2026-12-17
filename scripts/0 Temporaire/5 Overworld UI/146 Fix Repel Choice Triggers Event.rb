# When the repel effect ends, Scene_Map#display_repel_check shows a Yes/No choice via
# display_message (GamePlay::DisplayMessage#display_message), called directly from
# Scene_Map#update_scene_calling — outside of the common event interpreter.
#
# display_message blocks by looping message_update_scene, which calls Graphics.update then
# Scene_Map#update again (recursively, since Scene_Map responds_to?(:update)). Scene_Map#update
# starts with auto_transfert_update -> update_map_logic -> $game_player.update, which runs on
# every one of these recursive frames while the choice window is up.
#
# Game_Player#update_check_trigger reads Input.trigger?(:A) unconditionally (unlike the rest of
# update_check_trigger's callers, it isn't guarded by $game_temp.message_window_showing) and, if
# true, calls check_event_trigger_here/there to talk to whatever event the player faces or stands
# on. For ordinary interpreter-driven messages/choices this never fires because
# check_event_trigger_here/there both bail out early when $game_system.map_interpreter.running?,
# which is true for the whole duration of a common event's message. The repel prompt has no running
# interpreter, so that guard doesn't apply, and the very A press that answers "Oui/Non" also gets
# read as the action button: if the player is standing right in front of an event, it starts.
#
# Fix: also bail out of the action-button trigger check while a message window (repel's choice
# included) is showing, mirroring the protection interpreter-driven messages already have.
class Game_Player < Game_Character
  private

  # Check the triggers during the update
  # @param last_moving [Boolean] if the player was moving before
  def update_check_trigger(last_moving)
    if last_moving && !check_event_trigger_here([1, 2]) && !(debug? && Input::Keyboard.press?(Input::Keyboard::LControl))
      $wild_battle.update_encounter_count
    end
    return unless Input.trigger?(:A)
    return if $game_temp.message_window_showing

    result = check_event_trigger_here([0])
    result |= check_event_trigger_there([0, 1, 2])
    return if result

    check_diving_trigger_here
  end
end
