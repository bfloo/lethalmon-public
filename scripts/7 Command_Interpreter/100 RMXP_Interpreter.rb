class Interpreter_RMXP
    # ME stop command
    def me_stop
      Audio.me_stop
    end
end

class Interpreter < Interpreter_RMXP

  # Delete the provided event forever on a specific map
  # @param event_id [Integer] the id of the event to delete
  # @param map_id [Integer] the id of the map where the event lives
  def delete_event_forever_map_id(event_id, map_id)
    log_info("Event #{event_id} on map #{map_id} was marked for deletion forever.")
    $env.set_event_delete_state(event_id, map_id)

    # If the target map is currently loaded, also erase the event from memory
    $game_map.events[event_id]&.erase if map_id == $game_map.map_id
  end
end