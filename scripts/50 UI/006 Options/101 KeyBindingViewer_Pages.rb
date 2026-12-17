module UI
  # Extension of KeyBindingViewer adding a second page of virtual keys not
  # covered by the base KEYS list (L, R, L2, R2, START, SELECT, HOME).
  #
  # The cadre graphic (key_binding/cadre) is exactly sized for 8 rows and
  # there's no scrolling mechanism in this UI, so the extra keys are shown
  # on a second page reusing the very same row positions instead of adding
  # a scrollbar. Only one page's rows are visible at a time.
  #
  # This file fully replaces create_sprites/create_key (rather than calling
  # the ones defined in "100 KeyBindingViewer.rb") so that it can keep track
  # of every row's texts, which the base implementation doesn't expose. Its
  # visual style (color 32, no shadow, selector offsets) mirrors that file
  # on purpose and should be kept in sync if it ever changes.
  class KeyBindingViewer
    # Second page of keys: [name, PSDK label text id, description text id] (both ids in file 8995)
    KEYS_PAGE2 = [
      [:L, 0, 8],
      [:R, 1, 9],
      [:L2, 2, 10],
      [:R2, 3, 11],
      [:START, 4, 12],
      [:SELECT, 5, 13],
      [:HOME, 6, 14]
    ]
    # All the pages of keys shown by this viewer
    PAGES = [KEYS, KEYS_PAGE2].freeze

    # @return [Integer] index of the page currently displayed
    attr_reader :page

    # Change the page currently displayed
    # @param value [Integer]
    def page=(value)
      value = value.clamp(0, PAGES.size - 1)
      @page = value
      show_page(value)
      self.main_index = 0
      self.key_index = -1
    end

    # Tell in which direction the player just clicked to change page (-1, 0 or 1)
    # @return [Integer]
    def page_switch_request
      return 0 unless @page_nav_icons && Mouse.trigger?(:LEFT)
      return -1 if @page_nav_icons[0].simple_mouse_in?
      return 1 if @page_nav_icons[1].simple_mouse_in?

      return 0
    end

    # @return [Integer] number of pages shown by this viewer
    def page_count
      PAGES.size
    end

    # @return [Symbol] the Input key of the row currently highlighted, regardless of key_index
    def current_row_key
      PAGES[@page][@main_index][0]
    end

    # Update the live icons showing which key currently switches page
    def update
      @buttons.each(&:update)
      @page_nav_icons&.each(&:update)
    end

    # Set the new main index value
    # @param value [Integer]
    def main_index=(value)
      max = PAGES[@page].size
      value = max - 1 if value < 0
      value = 0 if value >= max
      @main_index = value
      @sub_selector.y = @main_selector.y = @y + FKT_Y + 16 * value + 1
    end

    # Get the current key (to update the Input::Keys)
    # @return [Symbol]
    def current_key
      return :A if @key_index < 0

      current_button&.key || :A
    end

    # Get the current key index according to the button
    # @return [Integer]
    def current_key_index
      return -1 if @key_index < 0

      current_button&.index || 0
    end

    # Update the blink animation
    def update_blink
      return unless @blinking

      @counter += 1
      if @counter == 30
        current_button&.visible = false
      elsif @counter >= 60
        current_button&.visible = true
        @counter = 0
      end
    end

    # Set the blinking state
    # @param value [Boolean] the new blinking state
    def blinking=(value)
      @blinking = value
      @counter = 0
      current_button&.visible = true unless value
    end

    private

    # Absolute row index (across both pages) of the row currently selected
    # @return [Integer]
    def current_row
      @page == 0 ? @main_index : KEYS.size + @main_index
    end

    # @return [UI::KeyBinding, UI::JKeyBinding, nil]
    def current_button
      return nil if @key_index < 0

      @buttons[current_row * 5 + @key_index]
    end

    def create_sprites
      @page = 0
      push(0, 0, 'key_binding/cadre')
      @main_selector = push(FT_X - 2, FKT_Y + 2, 'key_binding/selecteur_blue')
      @sub_selector = push(LT_X + 1, FKT_Y + 1, 'key_binding/selecteur_red')
      create_top_line
      create_page_navigation
      @row_texts = []
      @buttons = []
      KEYS.each_with_index { |key_info, index| create_key(index, *key_info, 8998) }
      KEYS_PAGE2.each_with_index { |key_info, index| create_key(index, *key_info, 8995) }
      show_page(0)
    end

    # Create the top line
    def create_top_line
      add_text(FT_X, 7, 100, 16, ext_text(8998, 0), color: 33).draw_shadow = false
      add_text(ST_X, 7, 100, 16, ext_text(8998, 1), color: 33).draw_shadow = false
      add_text(LT_X, 7, 100, 16, ext_text(8998, 2), color: 33).draw_shadow = false
    end

    # Create the page navigation row (left/right key icons + "Page x/y" text), placed above the
    # cadre, in the gap between it and the "Touches" banner, so it never competes for space with
    # the in-frame columns.
    #
    # Uses Android.android_ui_shortcut (same logic as the rest of the game's on-screen button
    # hints) so these icons follow the player's keyboard/controller icon preference instead of
    # always forcing the keyboard icon.
    def create_page_navigation
      icon_type = Android.android_ui_shortcut
      left_icon = push(133, -16, nil, :L, type: icon_type)
      @page_indicator = add_text(150, -15, 40, 16, page_indicator_text, 1, color: 9)
      right_icon = push(191, -16, nil, :R, type: icon_type)
      reset_icon = push(230, -16, nil, :Y, type: icon_type)
      add_text(248, -15, 60, 16, ext_text(8995, 16), 0, color: 9).draw_shadow = false
      @page_nav_icons = [left_icon, right_icon, reset_icon]
    end

    # Refresh the page indicator text
    def update_page_indicator
      @page_indicator.text = page_indicator_text
    end

    # @return [String]
    def page_indicator_text
      format(ext_text(8995, 15), cur: @page + 1, total: PAGES.size)
    end

    # Create a single key line, tracking its texts so they can be hidden/shown per page
    # @param index [Integer] Index of the key in its page (0-based, shared by both pages)
    # @param name [Symbol] name of the key in Input
    # @param psdk_text_id [Integer] id of the text telling the name of the key
    # @param descr_text_id [Integer] id of the text telling what the key does
    # @param file_id [Integer] id of the dialog file holding psdk_text_id/descr_text_id
    def create_key(index, name, psdk_text_id, descr_text_id, file_id)
      name_text = add_text(FT_X, FKT_Y + 16 * index, 100, 16, ext_text(file_id, psdk_text_id), color: 32)
      name_text.draw_shadow = false
      descr_text = add_text(ST_X, FKT_Y + 16 * index, 100, 16, ext_text(file_id, descr_text_id), color: 32)
      descr_text.draw_shadow = false
      @row_texts << [name_text, descr_text]
      4.times { |i| @buttons << push(LT_X + i * 16, FKT_Y + 16 * index, nil, name, i, type: KeyBinding) }
      @buttons << push(LT_X + 64, FKT_Y + 16 * index, nil, name, type: JKeyBinding)
    end

    # Show only the rows belonging to the given page
    # @param page [Integer]
    def show_page(page)
      page0_rows = KEYS.size
      total_rows = page0_rows + KEYS_PAGE2.size
      total_rows.times do |row|
        visible = page.zero? ? row < page0_rows : row >= page0_rows
        @row_texts[row].each { |text| text.visible = visible }
        (row * 5...(row * 5 + 5)).each { |i| @buttons[i].visible = visible }
      end
      update_page_indicator
    end
  end
end
