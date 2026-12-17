module UI
  module IVManager
    # Stat keys in display order: HP, ATK, DEF, ATS, DFS, SPD
    STAT_KEYS = %i[hp atk dfe ats dfs spd]
    # Stat labels displayed on screen
    def self.stat_labels
      [
        ext_text(TEXT_FILE_ID, 13),  # PV
        ext_text(TEXT_FILE_ID, 14),  # ATQ
        ext_text(TEXT_FILE_ID, 15),  # DEF
        ext_text(TEXT_FILE_ID, 16),  # ATS
        ext_text(TEXT_FILE_ID, 17),  # DFS
        ext_text(TEXT_FILE_ID, 18),  # VIT
      ]
    end
    # Pokemon IV instance variable names matching STAT_KEYS order
    STAT_IVARS = %i[@iv_hp @iv_atk @iv_dfe @iv_ats @iv_dfs @iv_spd]
    # RGB colors per stat (matching stat_bar.png exactly)
    STAT_COLORS_RGB = [
      [0, 255, 136],   # HP  - green
      [255, 68, 68],   # ATK - red
      [68, 136, 255],  # DEF - blue
      [255, 68, 255],  # ATS - magenta
      [68, 255, 221],  # DFS - teal
      [255, 204, 0]    # SPD - yellow
    ]
    # CSV text file ID for i18n (Data/Text/Dialogs/311115.csv)
    TEXT_FILE_ID = 311_115
    # Number of stats
    STAT_COUNT = 6
    # Step per Left/Right press
    IV_STEP = 1
    # IV range: 0 to 31
    IV_MAX = 31
    IV_COST = 50

    # --- Layout coordinates (320x240 base resolution) ---
    # Centered layout: frame(96) + gap(8) + stats(180) = 284 => margin = (320-284)/2 = 18
    HEADER_Y = 0
    # Party row at the top (centered dynamically, navigate with UP from stats)
    PARTY_ROW_Y = 16
    SLOT_WIDTH = 32
    SLOT_HEIGHT = 36
    SLOT_SPACING = 34
    # Pokemon panel (left side, below party row)
    POKEMON_PANEL_X = 18
    POKEMON_PANEL_Y = 54
    # Stat rows (right side, below party row)
    STAT_ROWS_X = 122
    STAT_ROWS_Y = 54
    STAT_ROW_PITCH = 22
    STAT_BAR_MAX_WIDTH = 98
    STAT_BAR_HEIGHT = 6
    # Total IV display (below stat rows) — shows sum of all 6 IVs, no cap
    TOTAL_BOX_X = 122
    TOTAL_BOX_Y = 188
  end
end