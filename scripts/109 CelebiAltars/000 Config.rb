# Celebi altars of the DJ28 (see README.md)
module CelebiAltars
  # Name of the altar events: CelebiAltar_morning, _day, _evening, _night (one per DungeonDayCycle::MOMENTS) and
  # CelebiAltar_center (Celebi's great altar). The name can start with § (no shadow).
  EVENT_NAME_PATTERN = /CelebiAltar_(morning|day|evening|night|center)\b/
  # Charset of Celebi when it appears on an altar that lights up
  CELEBI_CHARSET = '251_0'
  # Boss fight (Interpreter::BOSS_FIGHTS)
  BOSS_FIGHT = :dj28_celebi
  # Battle events (Data/Events/Battle/00064 DJ28_Celebi.rb), also used to recognize the battle
  BATTLE_ID = 64
  # Music of the boss battle (audio/bgm)
  BATTLE_BGM = 'DPPT 114 Battle! (Legendary Pokemon)'
  # Orb of Celebi (given by the great altar event), unlocks the altars when in the bag
  ORB_ITEM = :orbe_celebi
  # SE played when an altar lights up or changes the moment (audio/se)
  LIGHT_SE = '136-light02'
  # Screen flash when an altar lights up or changes the moment
  FLASH_COLOR = Color.new(170, 255, 170, 160)
  # Duration of the flash (frames)
  FLASH_FRAMES = 20
  # Celebi appearing on an altar that lights up: fade in, hold, fade out (frames)
  APPARITION_FRAMES = [20, 60, 30]
  # Graphics of the glow (fx-celebi-altar_morning, _day, _evening, _night): additive blend, see 004 Sprite.rb
  GLOW_PREFIX = 'fx-celebi-altar_'
  # Offset (px) pulling the glow down so that it's centered on the tile of the altar (64x64 frames, 32px tiles)
  GLOW_OFFSET_Y = 16
  # Height (px) by which Celebi is raised when it appears on a moment altar
  CELEBI_OFFSET_Y = 32
  # Glow of the altar of the current moment: min opacity, max opacity, period (frames)
  PULSE = [50, 200, 90]
  # Glow of the altars once Celebi is beaten or caught
  UNLOCKED_GLOW_OPACITY = 140
  # Duration of the fade of Celebi on the great altar (frames)
  CENTER_FADE_FRAMES = 40

  # Dialog file of the texts (Data/Text/Dialogs/51.csv)
  # @note Lines 61 & 62 are shown by the battle events, 63 to 65 are meant for the great altar event
  TEXT_FILE = DungeonSpawns::TEXT_FILE
  # Inscription of each altar
  TEXT_INSCRIPTIONS = { morning: 53, day: 54, evening: 55, night: 56 }
  # Altar lit (format params %<count>d and %<total>d available)
  TEXT_LIT = 57
  # Altar already lit
  TEXT_ALREADY_LIT = 58
  # All the altars are lit, Celebi waits on the great altar
  TEXT_ALL_LIT = 59
  # Inscription of the great altar
  TEXT_CENTER_HINT = 60
  # Switch to the moment of the altar? (one line per moment, the article changes with it)
  TEXT_SHIFT_ASK = { morning: 66, day: 69, evening: 70, night: 71 }
  # It's already the moment of the altar
  TEXT_SAME_MOMENT = { morning: 67, day: 72, evening: 73, night: 74 }
  # Great altar once Celebi is beaten or caught
  TEXT_CENTER_CALM = 68
end
