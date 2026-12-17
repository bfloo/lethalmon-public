module UI
  module PlanetLog
    # CSV text file ID for i18n (Data/Text/Dialogs/311121.csv) — adapt as needed
    TEXT_FILE_ID = 311_121
 
    # --- Layout coordinates (320x240 base resolution) ---
    SCREEN_WIDTH = 320
    HEADER_Y = 0
    # Dungeon row list (starts below header)
    DUNGEON_ROWS_X = 16
    DUNGEON_ROWS_Y = 18
    DUNGEON_ROW_PITCH = 30
    DUNGEON_ROW_WIDTH = 288
    DUNGEON_ROW_HEIGHT = 28
    # Width of the planet sprite assets — adjust here for layout tests
    PLANET_SPRITE_WIDTH = 288
    # Rotating list settings (selection stays at center slot)
    VISIBLE_SLOTS = 7
    ACTIVE_SLOT_INDEX = 3
    SCROLL_TIMING = 0.15
  end
end
 