module Gyms
  # Gym keys that change during the game and must survive a Gyms.synchronize
  # @note :faced tells the player was sent to the gym, won or not, and drives the
  #   LOST_AND_COMEBACK detection
  # @note :tm_unlocked tells the bonus TM shop granted the type of the gym, taking it
  #   out of the pool without the player ever facing it
  RUNTIME_KEYS = %i[faced tm_unlocked].freeze

  META = {
    GYM_IDS: [
      {
        id: 38,
        type_id: 2,
        type_symbol: :grass,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 39,
        type_id: 1,
        type_symbol: :water,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 41,
        type_id: 0,
        type_symbol: :fire,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 42,
        type_id: 17,
        type_symbol: :normal,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 43,
        type_id: 5,
        type_symbol: :fighting,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 68,
        type_id: 3,
        type_symbol: :electric,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 69,
        type_id: 16,
        type_symbol: :fairy,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 70,
        type_id: 13,
        type_symbol: :rock,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 71,
        type_id: 15,
        type_symbol: :bug,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 72,
        type_id: 6,
        type_symbol: :psychic,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 73,
        type_id: 12,
        type_symbol: :poison,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 103,
        type_id: 10,
        type_symbol: :flying,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 113,
        type_id: 11,
        type_symbol: :steel,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 114,
        type_id: 9,
        type_symbol: :ground,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 115,
        type_id: 8,
        type_symbol: :ghost,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 128,
        type_id: 14,
        type_symbol: :dragon,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 129,
        type_id: 4,
        type_symbol: :ice,
        faced: false,
        tm_unlocked: false
      },
      {
        id: 130,
        type_id: 7,
        type_symbol: :dark,
        faced: false,
        tm_unlocked: false
      }
    ].freeze
  }
end
