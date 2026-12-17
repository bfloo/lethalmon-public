# The Dungeon module encapsulates metadata related to dungeon environments.
#
# Constants:
#   META - A hash containing dungeon metadata:
#     :BIOMES - An array of biome symbols representing possible dungeon environments.
#     :DUNGEON_IDS - An array of hashes, each describing a dungeon with the following keys:
#       :name        - String identifier for the dungeon.
#       :id          - Integer unique ID for the dungeon.
#       :count       - Integer tracking the number of times the dungeon has been accessed or completed.
#       :repeatable  - Boolean indicating if the dungeon can be repeated.
#       :biomes      - Array of biome symbols applicable to the dungeon.
#
# Example usage:
#   Dungeon::META[:DUNGEON_IDS].each do |dungeon|
#     puts "Dungeon #{dungeon[:name]} is in biomes: #{dungeon[:biomes].join(', ')}"
#   end
#
# This structure is intended for organizing and accessing dungeon-related data,
# such as for game logic, level selection, or analytics.
module Dungeon
  # Recursively freezes all nested elements of a Hash or Array.
  #
  # @param obj [Object] The object to deep freeze.
  # @return [Object] The same object, now frozen.
  def self.deep_freeze(obj)
    case obj
    when Hash
      obj.each do |k, v|
        deep_freeze(k)
        deep_freeze(v)
      end
    when Array
      obj.each do |e|
        deep_freeze(e)
      end
    end
    obj.freeze
  end

  META = {
    BIOMES: %i[forest water rocky icy unknown dry mountain].freeze,
    DUNGEON_META: [
      {
        name: '1-DJ1a',
        id: 23,
        count: 0,
        repeatable: false,
        biomes: %i[forest]
      }, {
        name: '2-S52L',
        id: 25,
        count: 0,
        repeatable: false,
        biomes: %i[water]
      }, {
        name: '3-GN738',
        id: 26,
        count: 0,
        repeatable: false,
        biomes: %i[rocky]
      }, {
        name: '4-VS1P',
        id: 30,
        count: 0,
        repeatable: false,
        biomes: %i[forest]
      }, {
        name: '5-NM33',
        id: 31,
        count: 0,
        repeatable: false,
        biomes: %i[mountain]
      }, {
        name: '6-BW8c',
        id: 33,
        count: 0,
        repeatable: false,
        biomes: %i[rocky]
      }, {
        name: '7-491D',
        id: 34,
        count: 0,
        repeatable: false,
        biomes: %i[icy unknown]
      }, {
        name: '8-J23B',
        id: 36,
        count: 0,
        repeatable: false,
        biomes: %i[forest]
      }, {
        name: '9-RSC2b',
        id: 45,
        count: 0,
        repeatable: false,
        biomes: %i[unknown]
      }, {
        name: '10-VCe940',
        id: 47,
        count: 0,
        repeatable: false,
        biomes: %i[dry mountain]
      }, {
        name: '11-PX9E',
        id: 49,
        count: 0,
        repeatable: false,
        biomes: %i[forest]
      }, {
        name: '12-TRA?',
        id: 52,
        count: 0,
        repeatable: false,
        biomes: %i[unknown]
      }, {
        name: '13-SPk431',
        id: 53,
        count: 0,
        repeatable: false,
        biomes: %i[forest]
      }, {
        name: '14-IC78',
        id: 55,
        count: 0,
        repeatable: false,
        biomes: %i[icy rocky]
      }, {
        name: '15-SND70',
        id: 60,
        count: 0,
        repeatable: false,
        biomes: %i[dry]
      }, {
        name: '16-DSTR9900',
        id: 62,
        count: 0,
        repeatable: false,
        biomes: %i[forest icy]
      }, {
        name: '17-D4P8R7',
        id: 75,
        count: 0,
        repeatable: false,
        biomes: %i[unknown]
      }, {
        name: '18-DR09H7',
        id: 76,
        count: 0,
        repeatable: false,
        biomes: %i[dry]
      }, {
        name: '19-MT4RGT',
        id: 78,
        count: 0,
        repeatable: false,
        biomes: %i[icy mountain]
      }, {
        name: '20-TRA?',
        id: 80,
        count: 0,
        repeatable: false,
        biomes: %i[unknown]
      }, {
        name: '21-BcDSk',
        id: 84,
        count: 0,
        repeatable: false,
        biomes: %i[water]
      }, {
        name: '22-ZY718',
        id: 86,
        count: 0,
        repeatable: false,
        biomes: %i[forest mountain]
      }, {
        name: '23-D3PR5',
        id: 88,
        count: 0,
        repeatable: false,
        biomes: %i[water]
      }, {
        name: '24-FL3MGa',
        id: 90,
        count: 0,
        repeatable: false,
        biomes: %i[forest rocky]
      }, {
        name: '25-7Vls21',
        id: 104,
        count: 0,
        repeatable: false,
        biomes: %i[mountain rocky dry]
      }, {
        name: '26-SL1D3',
        id: 117,
        count: 0,
        repeatable: false,
        biomes: %i[mountain rocky]
      }, {
        name: '27-R38CSLT4',
        id: 119,
        count: 0,
        repeatable: false,
        biomes: %i[dry]
      }, {
        name: '28-T1mRRR',
        id: 126,
        count: 0,
        repeatable: false,
        biomes: %i[dry]
      }
    ].freeze
  }

  # Mapping of map IDs to sub-map IDs and their associated event IDs.
  # This structure is deep-frozen to prevent accidental mutation.
  REST_EVENTS = self.deep_freeze({
    23 => {
      23 => [4],
      109 => [3]
    },
    25 => {
      25 => [44],
      102 => [15]
    },
    26 => {
      26 => [51]
    },
    30 => {
      30 => [1]
    },
    31 => {
      31 => [2]
    },
    33 => {
      33 => [89],
      35 => [69]
    },
    34 => {
      34 => [246]
    },
    36 => {
      36 => [53],
      37 => [5]
    },
    45 => {
      45 => [2],
      46 => [72]
    },
    47 => {
      47 => [8],
      48 => [98]
    },
    49 => {
      49 => [2]
    },
    52 => {
      52 => [5],
      51 => [18],
      50 => [30]
    },
    53 => {
      53 => [13],
      54 => [14]
    },
    55 => {
      55 => [4],
      56 => [10],
      57 => [69],
      58 => [6],
      59 => [5],
      110 => [2]
    },
    60 => {
      60 => [16],
      61 => [6]
    },
    62 => {
      62 => [6],
      63 => [6]
    },
    75 => {
      75 => [122]
    },
    76 => {
      76 => [3],
      77 => [28]
    },
    78 => {
      78 => [11],
      79 => [28]
    },
    80 => {
      80 => [19]
    },
    84 => {
      84 => [1],
      85 => [6]
    },
    86 => {
      86 => [15],
    },
    88 => {
      88 => [2],
    },
    90 => {
      90 => [10],
      91 => [8]
    },
    104 => {
      104 => [3],
      105 => [3],
      106 => [21],
      107 => [3],
      108 => [3]
    },
    117 => {
      117 => [8],
    },
    119 => {
      120 => [207],
      121 => [25],
      122 => [25],
      123 => [12],
      124 => [229],
    }
  })
end
