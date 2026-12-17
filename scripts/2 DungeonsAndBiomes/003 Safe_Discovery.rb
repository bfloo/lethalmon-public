module Dungeon
  module_function

  # Triggers rest event logic for a given map by resetting self-switches 'A' and 'B' for each event.
  #
  # @param map_id [Integer] The ID of the map for which to process rest events.
  # @return [void]
  def rest_event(map_id)
    puts "rest event"
    return unless REST_EVENTS[map_id]

    REST_EVENTS[map_id].each do |sub_map_id, event_ids|
      event_ids.each do |event_id|
        Interpreter.new.set_self_switch(false, 'A', event_id, sub_map_id)
        Interpreter.new.set_self_switch(false, 'B', event_id, sub_map_id)
      end
    end
  end

  def reset_event_by_id(event_id, map_id, switches = [])
    switches.each do |sw|
      Interpreter.new.set_self_switch(false, sw, event_id, map_id)
    end
  end
end
