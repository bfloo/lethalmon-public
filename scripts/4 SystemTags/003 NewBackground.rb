module Battle
  class Logic
    class BattleInfo
      # zone type 11 reads index 12 after the engine's +1 shift,
      # so this must be the entry pushed after the last built-in one
      BACKGROUND_NAMES.push('temptag_dummy')
      BACKGROUND_NAMES.push('custom_darkgrass')
      BACKGROUND_NAMES.push('custom_flowergrass')
      BACKGROUND_NAMES.push('back_deepsand')
      BACKGROUND_NAMES.push('custom_watergrass')
      BACKGROUND_NAMES.push('custom_orange_grass')
    end
  end
end