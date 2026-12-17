module UI
  module PlanetTicket
    # CSV text file ID for i18n (Data/Text/Dialogs/311120.csv)
    TEXT_FILE_ID = 311_120
    # Environment biome keys in display order
    ENVIRONMENTS = %i[forest rocky icy dry water mountain unknown]
    # Number of environments
    ENVIRONMENT_COUNT = 7
    # Text IDs for biome names (indices 5-11 in the CSV)
    BIOME_NAME_BASE_ID = 5

    # --- Layout coordinates (320x240 base resolution) ---
    SCREEN_WIDTH = 320
    HEADER_Y = 0
    # Biome row list (starts below header)
    BIOME_ROWS_X = 16
    BIOME_ROWS_Y = 18
    BIOME_ROW_PITCH = 30
    BIOME_ROW_WIDTH = 288
    BIOME_ROW_HEIGHT = 28
    # Rotating list settings (7 visible slots, selection stays at center)
    VISIBLE_SLOTS = 7
    ACTIVE_SLOT_INDEX = 3
    SCROLL_TIMING = 0.15
  end
end
