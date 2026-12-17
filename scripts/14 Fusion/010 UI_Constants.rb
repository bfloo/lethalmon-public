module UI
  module Fusion
    # ID of the Data/Text/Dialogs/82.csv file holding every string of this UI
    TEXT_FILE_ID = 82

    # Order matches PFM::Pokemon IV/EV accessor suffixes (iv_hp, iv_atk, ...)
    STAT_KEYS = %i[hp atk dfe ats dfs spd]
    STAT_COUNT = 6

    # @return [Array<String>] localized stat labels, in STAT_KEYS order
    def self.stat_labels
      return (0..5).map { |index| ext_text(TEXT_FILE_ID, index) }
    end

    # @return [Array<String>] localized action row labels, in ACTION_KINDS order
    def self.action_labels
      return [ext_text(TEXT_FILE_ID, 6), ext_text(TEXT_FILE_ID, 7)]
    end
    # Max number of moves the fused Pokemon can start with
    MAX_MOVES = 4

    SCREEN_WIDTH = 320
    # Left padding reserved for the navigation cursor arrow (graphics/interface/arrow.png, 16x14) in front of a focusable row
    CURSOR_INDENT = 20

    LEFT_PANEL_X = 6
    RIGHT_PANEL_X = 166
    PANEL_WIDTH = 150

    # Action row: Sélectionner / Retirer, navigable with LEFT/RIGHT
    # (Fusionner lives in the bottom status text — it becomes the fuse button once ready)
    ACTION_ROW_Y = 4
    ACTION_ITEM_XS = [60, 180]
    ACTION_ITEM_WIDTH = 100
    ACTION_KINDS = %i[select remove]

    TOGGLE_TEXT_Y = 16

    PANEL_Y = 36
    # Relative y offsets within a panel for name/gender, nature and ability rows
    NATURE_ROW_Y = 14
    ABILITY_ROW_Y = 26

    STAT_ROWS_Y = 76
    STAT_ROW_PITCH = 11
    MOVE_ROWS_Y = STAT_ROWS_Y + STAT_COUNT * STAT_ROW_PITCH + 4
    MOVE_ROW_PITCH = 13

    STATUS_TEXT_Y = 204

    # Text color IDs (Fonts colors, graphics/windowskins/_colors.png)
    # 33 = default text color, 32 = information that will be passed on to the fused Pokemon
    DEFAULT_COLOR = 33
    INHERITED_COLOR = 32
  end
end
