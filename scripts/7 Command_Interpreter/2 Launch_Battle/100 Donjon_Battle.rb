class Interpreter

  
  # BOSS_FIGHTS is a hash that defines configuration data for various boss fights in the game.
  # Each key represents a unique boss encounter, and its value is a hash containing the following properties:
  #   :id        - Symbol representing the boss's identifier (usually a Pokémon species).
  #   :levels    - Array of integers or nil, specifying the boss's level at different stages/phases.
  #   :moves     - (Optional) Array of arrays or nil, listing the moves available to the boss at each stage.
  #   :bars      - Array of integers or nil, indicating the number of health bars the boss has at each stage.
  #   :boss_aura - Style of the aura shown around the boss (a type symbol, or true for the default color).
  #
  # Example boss entry:
  #   dj6_web_fight: {
  #     id: :joltik,
  #     levels: [6, 15, 20, nil, ...],
  #     moves: [[:fury_cutter, :electroweb, ...], ...],
  #     bars: [2, 2, 2, nil, ...],
  #     boss_aura: :bug
  #   }
  #
  # Boss entries may omit the :moves key if not applicable.
  # The use of nil in arrays indicates unused or undefined stages for a given boss.
  BOSS_FIGHTS = {
    dj6_web_fight: {
      id: :joltik,
      levels: [6, 15, 20, 30, 40, 52, nil, nil, nil],
      moves: [
        %i[fury_cutter electroweb bug_bite string_shot],
        %i[bug_bite string_shot electroweb fury_cutter],
        nil
      ],
      bars: [2, 2, 2, 2, 3, 3, nil, nil, nil],
      boss_aura: :electric
    },
    dj2_kyogre: {
      id: :kyogre,
      levels: [8, 12, 20, 30, 40, 48, nil, nil, nil],
      bars:   [2, 2, 3, 3, 3, 3, nil, nil, nil],
      boss_aura: :water
    },
    dj7_darkrai: {
      id: :darkrai,
      levels: [8, 15, 23, 35, 43, 49, nil, nil, nil],
      bars:   [2, 3, 3, 3, 4, 5, nil, nil, nil],
      boss_aura: :dark
    },
    dj9_regirock: {
      id: :regirock,
      levels: [8, 18, 25, 35, 45, 55, nil, nil, nil],
      bars:   [2, 3, 3, 3, 3, 4, nil, nil, nil],
      boss_aura: :rock
    },
    dj14_regice: {
      id: :regice,
      levels: [8, 18, 25, 35, 45, 55, nil, nil, nil],
      bars:   [2, 3, 3, 3, 3, 4, nil, nil, nil],
      boss_aura: :ice
    },
    dj17_giratina: {
      id: :giratina,
      levels: [7, 18, 25, 35, 45, 55, nil, nil, nil],
      bars:   [2, 3, 3, 3, 3, 4, nil, nil, nil],
      boss_aura: :ghost
    },
    dj18_heatmor: {
      id: :heatmor,
      levels: [7, 18, 25, 35, 45, 55, nil, nil, nil],
      bars:   [2, 3, 3, 3, 4, 5, nil, nil, nil],
      boss_aura: :fire
    },
    dj19_registeel: {
      id: :registeel,
      levels: [8, 18, 25, 35, 45, 55, nil, nil, nil],
      bars:   [2, 3, 3, 3, 3, 4, nil, nil, nil],
      boss_aura: :steel
    },
    regigigas_event: {
      id: :regigigas,
      levels: [45, 45, 45, 45, 45, 45, nil, nil, nil],
      bars:   [2, 3, 3, 3, 4, 5, nil, nil, nil],
      boss_aura: :normal
    },
    dj25_volcanion: {
      id: :volcanion,
      levels: [8, 18, 28, 38, 48, 58, nil, nil, nil],
      bars:   [2, 3, 3, 3, 3, 4, nil, nil, nil],
      boss_aura: :fire
    },
    dj1_type0: {
      id: :type_null,
      levels: [10, 18, 28, 38, 48, 58, nil, nil, nil],
      bars:   [2, 3, 3, 3, 4, 5, nil, nil, nil],
      boss_aura: :normal
    },
    dj10_groudon: {
      id: :groudon,
      levels: [8, 12, 20, 30, 40, 48, nil, nil, nil],
      bars:   [2, 2, 3, 3, 3, 3, nil, nil, nil],
      boss_aura: :ground
    },
    dj16_elgyem: {
      id: :elgyem,
      levels: [6, 12, 20, 30, 40, 48, nil, nil, nil],
      bars:   [2, 2, 3, 3, 3, 3, nil, nil, nil],
      boss_aura: :psychic
    },
    dj27_rayquaza: {
      id: :rayquaza,
      levels: [8, 12, 20, 30, 40, 48, nil, nil, nil],
      bars:   [2, 2, 3, 3, 3, 3, nil, nil, nil],
      boss_aura: :dragon
    },
    dj27_larvesta: {
      id: :larvesta,
      levels: [8, 12, 20, 30, 40, 48, nil, nil, nil],
      bars:   [2, 2, 3, 3, 3, 3, nil, nil, nil],
      boss_aura: :fire
    },
    dj27_volcarona: {
      id: :volcarona,
      levels: [8, 12, 20, 30, 40, 48, nil, nil, nil],
      bars:   [2, 2, 3, 3, 3, 3, nil, nil, nil],
      boss_aura: :fire
    },
    dj28_celebi: {
      id: :celebi,
      levels: [8, 12, 20, 30, 40, 48, nil, nil, nil],
      moves: [
        %i[confusion heal_bell leech_seed magical_leaf],
        nil
      ],
      bars:   [2, 2, 3, 3, 3, 3, nil, nil, nil],
      boss_aura: :psychic
    }
  }

  # A hash mapping battle identifiers to wild Pokémon encounter configurations.
  # Used for dungeon battles in the game.
  #
  # Structure:
  # * Each key is a unique battle identifier (e.g., :dj7_ghost_1)
  # * Each value is a hash containing:
  #   - :ids    => Array of Pokémon species symbols to encounter
  #   - :levels => Array of corresponding levels for each Pokémon
  #
  # The position in the :ids array corresponds to the same position in the :levels array,
  # allowing specific level assignments for each Pokémon in the encounter.
  #
  # @example Access a specific battle configuration
  #   ghost_encounter = WILD_FIGHTS[:dj7_ghost_1]
  #   pokemon_species = ghost_encounter[:ids]      # => [:gastly, :gastly, :gastly]
  #   pokemon_levels = ghost_encounter[:levels]    # => [7, 13, 21]
  WILD_FIGHTS = {
    dj7_ghost_1: {
      ids: %i[gastly gastly gastly haunter haunter gengar],
      levels: [7, 13, 21, 33, 43, 53]
    },
    dj7_ghost_2: {
      ids: %i[phantump phantump phantump trevenant trevenant trevenant],
      levels: [7, 13, 21, 33, 43, 53]
    },
    dj21_mantyke: {
      ids: %i[mantyke mantyke mantyke mantine mantine mantine],
      levels: [9, 18, 26, 35, 45, 53]
    },
    dj24_riolu: {
      ids: %i[riolu riolu riolu riolu riolu riolu],
      levels: [7, 16, 26, 36, 45, 53]
    },
    dj24_swablu: {
      ids: %i[swablu swablu swablu swablu swablu swablu],
      levels: [7, 16, 26, 36, 45, 53]
    },
    dj24_houndour: {
      ids: %i[houndour houndour houndour houndour houndour houndour],
      levels: [7, 16, 26, 36, 45, 53]
    },
    dj25_shiny_haxorus: {
      ids: %i[axew axew axew fraxure fraxure haxorus],
      levels: [10, 20, 30, 40, 50, 60]
    },
    dj25_karaclee: {
      ids: %i[sawk sawk sawk sawk sawk sawk],
      levels: [8, 18, 27, 36, 46, 53]
    },
    dj25_judokrak: {
      ids: %i[throh throh throh throh throh throh],
      levels: [8, 18, 27, 36, 46, 53]
    },
    dj1_venonat: {
      ids: %i[venonat venonat venonat venomoth venomoth venomoth],
      levels: [8, 16, 25, 33, 44, 50]
    },
    dj1_cramorant: {
      ids: %i[cramorant cramorant cramorant cramorant cramorant cramorant],
      levels: [10, 20, 30, 38, 45, 50]
    },
    dj13_gastly: {
      ids: %i[gastly gastly haunter haunter haunter gengar],
      levels: [12, 18, 26, 35, 45, 53]
    },
    dj13_sinistea: {
      ids: %i[sinistea sinistea sinistea polteageist polteageist polteageist],
      levels: [12, 18, 26, 35, 45, 53]
    },
    dj6_rotom: {
      ids: %i[rotom rotom rotom rotom rotom rotom],
      levels: [12, 18, 26, 35, 45, 53]
    }
  }

  # Initiates a wild battle between two creatures based on the player's current badge.
  # @param creature_one [Symbol, String] The identifier for the first creature in the WILD_FIGHTS data.
  # @param creature_two [Symbol, String] The identifier for the second creature in the WILD_FIGHTS data.
  # @return [void] Returns early if either creature doesn't have valid data or if levels can't be determined for the current badge.
  #
  # This method:
  # 1. Retrieves creature data from WILD_FIGHTS using the provided identifiers
  # 2. Determines appropriate levels for both creatures based on the player's badge
  # 3. Generates Pokemon objects with the correct species IDs and levels
  # 4. Initiates a wild battle with both Pokemon
  #
  # The battle only proceeds if both creatures have valid data and level information for the current badge.
  def handle_wild_fight(creature_one, creature_two)
    badge = $game_variables[988]

    data_one = WILD_FIGHTS[creature_one]
    data_two = WILD_FIGHTS[creature_two]
    return unless data_one && data_two

    @pokemon_one = [data_one[:ids][badge], data_one[:levels][badge]]

    @pokemon_two = [data_two[:ids][badge], data_two[:levels][badge]]

    call_battle_wild(*@pokemon_one, *@pokemon_two)
  end

  def handle_wild_solo_fight(creature_one)
    badge = $game_variables[988]

    data_one = WILD_FIGHTS[creature_one]
    return unless data_one

    @pokemon_one = [data_one[:ids][badge], data_one[:levels][badge]]


    call_battle_wild(*@pokemon_one)
  end

  # Handles the setup and execution of a boss fight based on the provided identifier
  #
  # @param symbol [Symbol] The identifier key for the boss fight in the BOSS_FIGHTS constant
  # @param battle_id [Integer] scripted battle events to load (Data/Events/Battle/{id} *.rb)
  # @return [nil] Returns nil if level or bars aren't defined for the current badge level
  #
  # This method:
  # 1. Retrieves boss configuration from BOSS_FIGHTS using the symbol parameter
  # 2. Gets the player's current badge level from game variable 988
  # 3. Determines the boss's level, HP bars, and moves based on badge level
  # 4. Creates a boss Pokémon with appropriate parameters
  # 5. Initiates the boss battle
  #
  # Dependencies:
  # - BOSS_FIGHTS constant with boss configuration data
  # - $game_variables[988] for current badge level
  # - PFM::Pokemon.generate_from_hash for Pokémon creation
  # - call_battle_boss method for battle initiation
  def handle_boss_fight(symbol, battle_id: 1)
    data = BOSS_FIGHTS[symbol]
    badge = $game_variables[988]

    @pokemon = PFM::Pokemon.generate_from_hash(
      id: data[:id],
      level: data[:levels][badge],
      boss: true,
      nb_bars_hp: data[:bars][badge],
      moves: data[:moves] && data[:moves][badge],
      boss_aura: data[:boss_aura]
    )

    call_battle_boss(@pokemon, battle_id: battle_id)
  end
end
