class Interpreter
  # Maps a dungeon id ($game_variables[999]) to the location of that dungeon's legendary boss
  # event. Once the boss has been fought, that event gets erased (erase_event / set_event_delete_state),
  # so get_event_delete_state on this location tells us the legendary is done for that dungeon.
  LEGENDARY_EVENTS = {
    25 => { event_id: 49, map_id: 25 },
    47 => { event_id: 121, map_id: 48 },
    75 => { event_id: 119, map_id: 75 },
    49 => { event_id: 72, map_id: 49 },
    119 => { event_id: 3, map_id: 125 },
  }.freeze

  # Maps a dungeon id ($game_variables[999]) to the postgame marker event to turn on (self switch A)
  # once LEGENDARY_EVENTS tells us that dungeon's legendary has already been defeated.
  LEGENDARY_POSTGAME_EVENTS = {
    25 => { event_id: 64, map_id: 25 },
    47 => { event_id: 130, map_id: 48 },
    75 => { event_id: 151, map_id: 75 },
    49 => { event_id: 81, map_id: 49 },
    119 => { event_id: 9, map_id: 125 },
  }.freeze

  # Checks whether the legendary boss tied to the current dungeon ($game_variables[999]) has
  # already been defeated and, if so, turns on that dungeon's postgame marker event.
  def check_for_legendary_postgame
    dungeon_id = $game_variables[999]
    legendary_event = LEGENDARY_EVENTS[dungeon_id]
    return unless legendary_event

    return unless $env.get_event_delete_state(legendary_event[:event_id], legendary_event[:map_id])

    postgame_event = LEGENDARY_POSTGAME_EVENTS[dungeon_id]
    return unless postgame_event

    set_self_switch(true, 'A', postgame_event[:event_id], postgame_event[:map_id])
  end
end
