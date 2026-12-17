module UI
  # Show a panel about the currently visited zone on the map
  class MapPanel < SpriteStack
    private

    def create_text
      map_name = @zone.name
      if @zone.panel_id == 10
        color = 0
      else
        color = 10
      end
      map_name.gsub!(/\\c\[([0-9]+)\]/) do
        color = $1.to_i
        nil
      end
      fixed_map_name = PFM::Text.parse_string_for_messages(map_name)
      log_debug(@zone.panel_id)
      add_text(0, -2, @stack.first.width, @stack.first.height, fixed_map_name, 1, color: color)
      case @zone.panel_id
        # Panel ID des Planètes
        when 9
          Discord::RichPresence.update(
            details: ext_text(68, 2),
            state: map_name
          )
        # Panel ID du Vaisseau
        when 10
          Discord::RichPresence.update(
            details: ext_text(68, 3),
            state: ext_text(68, 4)
          )
        # Panel ID Ultra-Dimension
        when 11
          Discord::RichPresence.update(
            details: ext_text(68, 5),
            state: ext_text(68, 6)
          )
        else
      end
    end

    def initial_coordinates
      return [100, -30]
    end
  end
end
