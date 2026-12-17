module GamePlay
  # Help page of the Randomizer options menu (X button, see 030 Randomizer_Options): what Full random and Seeded
  # mean, on two description panels of the game Options side by side, and a note for the other settings
  class RandomizerHelp < BaseCleanUpdate::FrameBalanced
    # Ids (Data/Text/Dialogs/700.csv) of the page title and of the note under the panels
    TITLE_ID = 26
    NOTE_ID = 29
    # Panels shown side by side, Full random then Seeded: [title id, text id]
    PANELS = [[3, 27], [4, 28]].freeze
    # Width of a panel (options/description), two of them fill the screen
    PANEL_WIDTH = 160
    # Y of the panels, right under the title bar
    PANEL_Y = 28
    # Text box of the note under the panels (x, y, width, height)
    NOTE_RECT = [8, 188, 304, 13].freeze
    # Content of a panel, read by UI::Options::Description
    PanelData = Struct.new(:name, :description)

    # Close the help with A, B or X
    # @return [Boolean]
    def update_inputs
      return true unless Input.trigger?(:A) || Input.trigger?(:B) || Input.trigger?(:X)

      close
      return false
    end

    # Update the mouse interactions (back button)
    # @param moved [Boolean] if the mouse moved durring the frame
    # @return [Boolean]
    def update_mouse(moved)
      update_mouse_ctrl_buttons(@base_ui.ctrl, [nil, nil, nil, :close], true)
      return false
    end

    # Update the help graphics
    def update_graphics
      @base_ui.update_background_animation
    end

    private

    def close
      play_cancel_se
      @running = false
    end

    def create_graphics
      create_viewport
      @base_ui = UI::OptionsUI.new(@viewport, [nil, nil, nil, ext_text(9000, 13)])
      @frame = Sprite.new(@viewport).set_bitmap('options/frame_load', :interface)
      @texts = UI::SpriteStack.new(@viewport)
      @texts.add_text(239, 5, 0, 16, text(TITLE_ID), 1, 1, color: 32)
      create_panels
      create_note
    end

    def create_panels
      PANELS.each_with_index do |(title_id, text_id), index|
        panel = UI::Options::Description.new(@viewport)
        panel.set_position(index * PANEL_WIDTH, PANEL_Y)
        panel.data = PanelData.new(text(title_id), text(text_id))
      end
    end

    def create_note
      note = @texts.with_font(20) { @texts.add_text(*NOTE_RECT, '', color: 32) }
      note.draw_shadow = false
      note.multiline_text = text(NOTE_ID)
    end

    # @param id [Integer] id of the text in 700.csv
    # @return [String]
    def text(id)
      return ext_text(PFM::Randomizer::TEXT_FILE_ID, id)
    end
  end
end
