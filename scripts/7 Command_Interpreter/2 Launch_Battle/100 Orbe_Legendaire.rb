class Interpreter


  # LEGENDARY_BATTLES is a hash mapping legendary orb symbols to their respective battle configurations.
  # Each key represents a unique orb (e.g., :orbe_regirock) and its value is a hash containing:
  #   :badge - (Integer) The minimum badge number required to trigger the battle.
  #   :id    - (Symbol) The identifier for the legendary Pokémon to be encountered.
  #   :level - (Integer, Proc) The level at which the Pokémon will appear in battle.
  #            A Proc is called when the battle is launched, allowing dynamic levels
  #            (e.g. based on the player's badge count in $game_variables[988]).
  #   :bgm   - (String) The file path to the background music played during the battle.
  #
  # Example usage:
  #   LEGENDARY_BATTLES[:orbe_regirock][:level] # => 40
  #
  # This structure allows easy configuration and retrieval of battle settings for legendary encounters.
  LEGENDARY_BATTLES = {
    orbe_regirock: {
      badge: 3,
      id: :regirock,
      level: 40,
      bgm: 'ORAS Regis Theme'
    },
    orbe_darkrai: {
      badge: 4,
      id: :darkrai,
      level: 55,
      bgm: 'DPPT 114 Battle! (Legendary Pokemon)'
    },
    orbe_mew: {
      badge: 0,
      id: :mew,
      level: 5,
      bgm: 'DPPT 114 Battle! (Legendary Pokemon)'
    },
    orbe_regice: {
      badge: 3,
      id: :regice,
      level: 40,
      bgm: 'ORAS Regis Theme'
    },
    orbe_kyogre: {
      badge: 5,
      id: :kyogre,
      level: 70,
      bgm: 'ORAS Kyogre Groudon Theme'
    },
    orbe_giratina: {
      badge: 5,
      id: :giratina,
      level: 70,
      bgm: 'DPPT 134 Battle! Giratina'
    },
    orbe_registeel: {
      badge: 3,
      id: :registeel,
      level: 40,
      bgm: 'ORAS Regis Theme'
    },
    orbe_zygarde: {
      badge: 2,
      id: :zygarde,
      level: 30,
      bgm: 'ZA 065 Battle Zygarde10'
    },
    orbe_regigigas: {
      badge: 3,
      id: :regigigas,
      level: 45,
      bgm: 'ORAS Regis Theme'
    },
    orbe_mewtwo: {
      badge: 5,
      id: :mewtwo,
      level: 70,
      bgm: 'ZA 214 Battle (Mewtwo)'
    },
    orbe_zacian: {
      badge: 5,
      id: :zacian,
      level: 70,
      bgm: 'SwSh 113 Battle! (Zacian  -  Zamazenta)'
    },
    orbe_zamazenta: {
      badge: 5,
      id: :zamazenta,
      level: 70,
      bgm: 'SwSh 113 Battle! (Zacian  -  Zamazenta)'
    },
    orbe_volcanion: {
      badge: 4,
      id: :volcanion,
      level: 55,
      bgm: 'Volcanion Theme'
    },
    orbe_type0: {
      badge: 0,
      id: :type_null,
      level: -> { [10, 20, 30, 40, 55, 65][$game_variables[988].clamp(0, 5)] },
      bgm: 'Battle! Aether Gladion Remix by Zame'
    },
    orbe_groudon: {
      badge: 5,
      id: :groudon,
      level: 70,
      bgm: 'ORAS Kyogre Groudon Theme'
    },
    orbe_rayquaza: {
      badge: 5,
      id: :rayquaza,
      level: 70,
      bgm: 'ORAS 102 Battle! (Rayquaza)'
    },
    # Orbe gagnée aux autels du DJ28 (scripts/109 CelebiAltars, combat :dj28_celebi de Donjon_Battle.rb)
    orbe_celebi: {
      badge: 1,
      id: :celebi,
      level: 20,
      bgm: 'DPPT 114 Battle! (Legendary Pokemon)'
    },
    orbe_dialga: {
      badge: 5,
      id: :dialga,
      level: 70,
      bgm: 'DPPT 073 Battle! (Dialga & Palkia)'
    },
    orbe_palkia: {
      badge: 5,
      id: :palkia,
      level: 70,
      bgm: 'DPPT 073 Battle! (Dialga & Palkia)'
    },
    orbe_reshiram: {
      badge: 5,
      id: :reshiram,
      level: 70,
      bgm: 'BW 236a Battle! (Reshiram)'
    },
    orbe_zekrom: {
      badge: 5,
      id: :zekrom,
      level: 70,
      bgm: 'BW 236b Battle! (Zekrom)'
    },
    orbe_latias: {
      badge: 4,
      id: :latias,
      level: 55,
      bgm: 'ORAS 008 Battle! (Wild Pokemon)'
    },
    orbe_latios: {
      badge: 4,
      id: :latios,
      level: 55,
      bgm: 'ORAS 008 Battle! (Wild Pokemon)'
    },
    orbe_ho_oh: {
      badge: 5,
      id: :ho_oh,
      level: 70,
      bgm: 'HGSS 187 Battle! (Ho-Oh)'
    },
    orbe_lugia: {
      badge: 5,
      id: :lugia,
      level: 70,
      bgm: 'HGSS 275 Battle! (Lugia)'
    }
  }


  # Determines if the player can fight a legendary battle based on badge requirements.
  # Retrieves the required badge for the legendary battle associated with the stored item,
  # updates game variable 942 with this badge value, and checks if the player's badge count
  # (stored in game variable 988) meets or exceeds the requirement.
  #
  # @return [Boolean] true if the player has enough badges to fight the legendary, false otherwise.
  def can_fight_legendary?
    needed_badge = LEGENDARY_BATTLES[@stored_item][:badge]

    $game_variables[942] = needed_badge

    $game_variables[988] >= needed_badge
  end

  def can_place_orb?
    return false if @orb_placed.nil?
    needed_badge = LEGENDARY_BATTLES[@orb_placed][:badge]

    $game_variables[942] = needed_badge

    $game_variables[988] >= needed_badge
  end
  # Launches a battle against a legendary Pokémon using the stored item as a key.
  #
  # Retrieves the battle configuration from LEGENDARY_BATTLES using @stored_item.
  # If the configuration is invalid, logs an error and aborts.
  # Sets up the battle information, including player party and battle background music.
  # Generates the legendary Pokémon for the opponent's party based on the configuration.
  # Allows the player to lose the battle.
  # Initiates the battle scene with the configured battle information.
  #
  # @return [void]
  def launch_orb_legendary_battle
    config = LEGENDARY_BATTLES[@orb_placed] or (log_error("Orb not conformed for battle: #{@orb_placed}") and return)

    bi = Battle::Logic::BattleInfo.new
    bi.add_party(0, *bi.player_basic_info)
    bi.battle_bgm = config[:bgm]

    level = config[:level]
    level = level.call if level.respond_to?(:call)
    party = [PFM::Pokemon.generate_from_hash(id: config[:id], level: level)]
    bi.add_party(1, party, nil, nil, nil, nil, nil, 3)

    $scene.call_scene(Battle::Scene, bi)
  end
end
