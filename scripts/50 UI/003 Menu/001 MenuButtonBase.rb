module UI
  class PSDKMenuButtonBase < SpriteStack
    remove_const :BASIC_COORDINATE
    remove_const :OFFSET_COORDINATE
    remove_const :SELECT_POSITION_OFFSET
    remove_const :ANGLE_VARIATION
    # Basic coordinate of the button on screen
    BASIC_COORDINATE = [25, 23]
    # Offset between each button
    OFFSET_COORDINATE = [100, 0]
    # Offset between selected position and unselected position
    SELECT_POSITION_OFFSET = [0, 0]
    # Angle variation of the icon in one direction
    ANGLE_VARIATION = 0

    def create_sprites
      create_background
      create_icon
      create_text
    end

    # Compute the button x, y coordinate on the screen based on index
    # @param index [Integer]
    # @return [Array<Integer>]
    def coordinates(index)
      buttons_per_row = 3
      button_width = 98  # espace horizontal entre deux boutons
      button_height = 100  # espace vertical entre les lignes

      row = index / buttons_per_row
      col = index % buttons_per_row

      x = BASIC_COORDINATE.first + col * button_width
      y = BASIC_COORDINATE.last + row * button_height

      return x, y
    end

    def create_icon
      # @type [SpriteSheet]
      @icon = add_sprite(2, 2, 'menu_icons', 2, 8, type: SpriteSheet)
      @icon.select(0, icon_index)
      @icon.set_origin(@icon.width / 2, @icon.height / 2)
      @icon.set_position(@icon.x + @icon.ox, @icon.y + @icon.oy)
    end
    def create_text
      add_text(37, 68, 0, 23, text.sub(PFM::Text::TRNAME[0], $trainer.name), 1, 1, color: 9)
    end

    # Get the text based on the index
    # @return [Integer]
    def text
      case @index
      when 0 then return text_get(14, 0) # PARTY
      when 1 then return text_get(14, 2) # BAG
      when 2 then return 'PC'
      when 3 then return text_get(14, 3) # TCARD
      when 4 then return text_get(14, 4) # Options
      when 5 then return text_get(14, 1) # Dex
      when 6 then return text_get(14, 5) # Save
      else
        return ext_text(9000, 26) # Quit
      end
    end
  end

  class MenuOptionBar < SpriteStack
    # Create a new Option Bar
    # @param viewport [Viewport]
    # @param index [Integer]
    def initialize(viewport)
      super(viewport)
      create_sprites
      create_quest_book
    end

    private

    def create_sprites
      @option_bar = add_sprite(0, 0, 'option_bar', type: Sprite)

      # Labels of Data/Text/Dialogs/150005.csv: 0 = Title Screen, 1 = Extraction
      shortcut_text = ext_text(150_005, $game_switches[Yuki::Sw::In_Dungeon] ? 1 : 0)

      if $options.language == 'fr'
        add_sprite(225, 220, NO_INITIAL_IMAGE, :Y, type: Android.android_ui_shortcut)
        add_sprite(224, 219, "buttons")

        with_font(20) do
          add_text(241, 218, 0, 23, ext_text(1, 24), 0, color: 32).draw_shadow = false
        end

        add_sprite(145, 220, NO_INITIAL_IMAGE, :X, type: Android.android_ui_shortcut)
        add_sprite(144, 219, "buttons")

        with_font(20) do
          add_text(162, 218, 0, 23, shortcut_text, 0, color: 32).draw_shadow = false
        end
      else # en, it, zh: layout sized for the English labels
        add_sprite(254, 220, NO_INITIAL_IMAGE, :Y, type: Android.android_ui_shortcut)
        add_sprite(252, 219, "buttons_en")

        with_font(20) do
          add_text(270, 218, 0, 23, ext_text(1, 24), 0, color: 32).draw_shadow = false
        end

        add_sprite(175, 220, NO_INITIAL_IMAGE, :X, type: Android.android_ui_shortcut)
        add_sprite(173, 219, "buttons")

        with_font(20) do
          add_text(191, 218, 0, 23, shortcut_text, 0, color: 32).draw_shadow = false
        end
      end
    end

    def create_quest_book
      @quest_book = add_sprite(4, 212, 'quest_book')
      @quest_book.z = 200

      with_font(20) do
        add_text(50, 218, 0, 23, ext_text(1, 35), 0, color: 32).draw_shadow = false
      end

      add_sprite(35, 220, NO_INITIAL_IMAGE, :R, type: Android.android_ui_shortcut)
      add_sprite(34, 219, "buttons_en")
    end

  end
end