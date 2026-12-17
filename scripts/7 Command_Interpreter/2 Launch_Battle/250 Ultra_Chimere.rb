class Interpreter
  ULTRA_BEAST = {
    nihilego: {
      ids: %i[nihilego nihilego nihilego nihilego nihilego nihilego],
      levels: [10, 20, 30, 40, 50, 55]
    },
    buzzwole: {
      ids: %i[buzzwole buzzwole buzzwole buzzwole buzzwole buzzwole],
      levels: [10, 20, 30, 40, 50, 55]
    },
    pheromosa: {
      ids: %i[pheromosa pheromosa pheromosa pheromosa pheromosa pheromosa],
      levels: [10, 20, 30, 40, 50, 55]
    },
    xurkitree: {
      ids: %i[xurkitree xurkitree xurkitree xurkitree xurkitree xurkitree],
      levels: [10, 20, 30, 40, 50, 55]
    },
    celesteela: {
      ids: %i[celesteela celesteela celesteela celesteela celesteela celesteela],
      levels: [10, 20, 30, 40, 50, 55]
    },
    kartana: {
      ids: %i[kartana kartana kartana kartana kartana kartana],
      levels: [10, 20, 30, 40, 50, 55]
    },
    guzzlord: {
      ids: %i[guzzlord guzzlord guzzlord guzzlord guzzlord guzzlord],
      levels: [10, 20, 30, 40, 50, 55]
    },
    necrozma: {
      ids: %i[necrozma necrozma necrozma necrozma necrozma necrozma],
      levels: [10, 20, 30, 40, 50, 55]
    },
    naganadel: {
      ids: %i[poipole poipole poipole poipole naganadel naganadel],
      levels: [10, 20, 30, 40, 50, 55]
    },
    stakataka: {
      ids: %i[stakataka stakataka stakataka stakataka stakataka stakataka],
      levels: [10, 20, 30, 40, 50, 55]
    },
    blacephalon: {
      ids: %i[blacephalon blacephalon blacephalon blacephalon blacephalon blacephalon],
      levels: [10, 20, 30, 40, 50, 55]
    },
    lunala: {
      ids: %i[cosmog cosmog cosmog cosmoem cosmoem lunala],
      levels: [10, 20, 30, 40, 50, 55]
    },
    solgaleo: {
      ids: %i[cosmog cosmog cosmog cosmoem cosmoem solgaleo],
      levels: [10, 20, 30, 40, 50, 55]
    }
  }

  def handle_ub_fight(creature_one)
    badge = $game_variables[988]

    data_one = ULTRA_BEAST[creature_one]
    return unless data_one

    @pokemon_one = [data_one[:ids][badge], data_one[:levels][badge]]

    call_battle_wild(*@pokemon_one)
  end
end