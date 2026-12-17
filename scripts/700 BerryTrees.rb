module Yuki
  # Module that manage the growth of berries.
  # @author Nuri Yuri
  #
  # Berry data structure :
  #   PFM.game_state.berries[map_id][event_id] = [berry_id, stage, watered]
  #
  # Stages :
  #   0 = Just planted
  #   1 = Sprouted (no berry)
  #   2 = Sprouted (one berry)
  #   3 = Sprouted (multiple berries)
  #
  # Watering :
  #   A plant can only be watered once per stage.
  #   Watering advances the plant to the next stage immediately.
  #
  # Manual growth :
  #   Use Yuki::Berries.grow(event_id) to manually advance a plant by one stage.
  module Berries
    CAN_HARVEST = %i[graine_willia graine_sitrus graine_prine graine_pecha graine_oran graine_mepo graine_maron graine_fraive graine_ceriz]
    SEED_TO_BERRY = {
      1111 => 149,
      1112 => 152,
      1113 => 150,
      1114 => 154,
      1115 => 155,
      1116 => 151,
      1117 => 157,
      1118 => 158,
      1119 => 153
    }

    module_function

    # Init a berry tree
    # @param map_id [Integer] id of the map where the berry tree is
    # @param event_id [Integer] id of the event where the berry tree is shown
    # @param berry_id [Symbol, Integer] db_symbol or ID of the berry Item in the database
    # @param stage [Integer] the initial growth stage (0..3)
    def init_berry(map_id, event_id, berry_id, stage = 3)
      return unless data_item(berry_id).is_berry

      data = find_berry_data(map_id)[event_id] = Array.new(3, 0)
      data[0] = data_item(berry_id).id
      data[1] = stage
      data[2] = 0 # not watered
    end

    # Test if a berry is on an event
    # @param event_id [Integer] ID of the event
    # @return [Boolean]
    def here?(event_id)
      return false unless (data = @data[event_id])

      return data[0] != 0
    end

    # Retrieve the ID of the berry that is planted on an event
    # @param event_id [Integer] ID of the event
    # @return [Integer]
    def get_berry_id(event_id)
      return 0 unless (data = @data[event_id])

      return data[0]
    end

    # Retrieve the Internal ID of the berry (text_id)
    # @param event_id [Integer] ID of the event
    # @return [Integer]
    def get_berry_internal_id(event_id)
      return 0 unless (data = @data[event_id])

      item_id = data[0]
      if item_id < 213
        return item_id - 149
      elsif item_id > 685
        return item_id - 622
      end

      return 0
    end

    # Retrieve the stage of a berry
    # @param event_id [Integer] ID of the event
    # @return [Integer]
    def get_stage(event_id)
      return 0 unless (data = @data[event_id])

      return data[1]
    end

    # Tell if the berry has already been watered
    # @param event_id [Integer] ID of the event
    # @param map_id [Integer] ID of the map (defaults to current map)
    # @return [Boolean]
    def watered?(event_id, map_id = $game_map.map_id)
      map_data = find_berry_data(map_id)
      return false unless (data = map_data[event_id])
 
      return data[2] == 1
    end

    # Water a berry : advances it by one stage immediately.
    # Can only be done once total. Does nothing if already watered or fully grown.
    # @param event_id [Integer] ID of the event
    # @param map_id [Integer] ID of the map (defaults to current map)
    def water(event_id, map_id = $game_map.map_id)
      map_data = find_berry_data(map_id)
      return unless (data = map_data[event_id])
      return if data[2] == 1    # already watered
      return if data[1] >= 3    # already fully grown
 
      data[2] = 1
      grow(event_id, map_id)
    end

    # Plant a berry
    # @param event_id [Integer] ID of the event
    # @param seed_id [Integer] ID of the seed Item in the database
    # @param map_id [Integer] ID of the map (defaults to current map)
    def plant(event_id, seed_id, map_id = $game_map.map_id)
      berry_id = SEED_TO_BERRY[seed_id]
      return unless berry_id
      return unless data_item(berry_id).is_berry

      map_data = find_berry_data(map_id)
      map_data[event_id] = Array.new(3, 0) unless map_data[event_id]
      data = map_data[event_id]
      data[0] = berry_id
      data[1] = 0 # stage: just planted
      data[2] = 0 # not watered
      update_event(event_id, data)
    end

    # Manually advance a berry by one growth stage.
    # Does nothing if the berry is fully grown (stage 3) or absent.
    # @param event_id [Integer] ID of the event
    # @param map_id [Integer] ID of the map (defaults to current map)
    def grow(event_id, map_id = $game_map.map_id)
      map_data = find_berry_data(map_id)
      return unless (data = map_data[event_id])
      return if data[0] == 0
      return if data[1] >= 3
 
      data[1] += 1
      update_event(event_id, data)
    end

    # Take the berries from the berry tree.
    # Stage 2 : gives exactly 1 berry.
    # Stage 3 : gives 2 to 4 berries (random).
    # Any other stage : does nothing.
    # @param event_id [Integer] ID of the event
    # @param map_id [Integer] ID of the map (defaults to current map)
    # @return [Integer, nil] the number of berries taken, or nil if not harvestable
    def take(event_id, map_id = $game_map.map_id)
      map_data = find_berry_data(map_id)
      return unless (data = map_data[event_id])
      return unless data_item(data[0]).is_berry
 
      amount = case data[1]
               when 2 then 1
               when 3 then 2 + rand(3) # 2, 3 or 4
               else return
               end
 
      $bag.add_item(data[0], amount)
      data[0] = 0
      update_event(event_id, data)
      return amount
    end

    # Initialization of the Berry management
    def init
      @data = find_berry_data($game_map.map_id)
      @data.each do |event_id, data|
        update_event(event_id, data)
      end
      MapLinker.added_events.each do |map_id, stack|
        berry_data = find_berry_data(map_id)
        stack.each do |event|
          if (data = berry_data[event.original_id])
            update_event(event.id, data)
          end
        end
      end
    end

    # Update of the berry event graphics
    # @param event_id [Integer] id of the event where the berry tree is shown
    # @param data [Array] berry data
    def update_event(event_id, data)
      return unless (event = $game_map.events[event_id])
      return event.opacity = 0 if data[0] == 0

      stage = data[1]
      event.character_name = stage == 0 ? PLANTED_CHAR : "Z_B#{data[0]}"
      event.direction = event_direction(stage)
      event.opacity = 255
    end

    # Retrieve the event direction based on the berry stage
    # @param stage [Integer] the growth stage of the berry
    def event_direction(stage)
      case stage
      when 1
        # 1 jour de pousse
        puts "1"
        return 2
      when 2
        puts "2"
        # 2 jours de pousse - 1 baie récoltable
        return 6
      when 3
        puts "3"
        # 3 jours dee pousse - +d'1 baies récoltable
        return 8
      else
        return 8
      end
    end

    # Search the Berry data of the map
    # @param map_id [Integer] id of the Map
    def find_berry_data(map_id)
      data = PFM.game_state.berries ||= {}
      return data[map_id] ||= {}
    end

    # Return the berry data
    def data
      @data
    end

    ::Scheduler.add_message(:on_warp_process, 'Scene_Map', 'Init baies', 99, self, :init)
    ::Scheduler.add_message(:on_init, 'Scene_Map', 'Init baies', 99, self, :init)
  end
end