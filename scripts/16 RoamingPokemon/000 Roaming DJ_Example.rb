RoamingPokemon.register(
  key: :dj_example_fleeing,
  pokemon: [
    { id: :ralts, level: 7 },
    { id: :ralts, level: 13 },
    { id: :kirlia, level: 21 },
    { id: :kirlia, level: 33 },
    { id: :kirlia, level: 43 },
    { id: :gardevoir, level: 53 }
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj_example_aggressive,
  pokemon: [
    { id: :swellow, level: 7 },
    { id: :shinx, level: 13 },
    { id: :luxio, level: 21 },
    { id: :luxio, level: 33 },
    { id: :luxio, level: 43 },
    { id: :luxray, level: 53 }
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj1_natu,
  pokemon: [
    { id: :natu, level: 7, moves: [:leer, :peck, :teleport, :confuse_ray] },
    { id: :natu, level: 16, moves: [:leer, :peck, :teleport, :confuse_ray] },
    { id: :xatu, level: 24, moves: [:leer, :peck, :night_shade, :confuse_ray] },
    { id: :xatu, level: 34 },
    { id: :xatu, level: 42 },
    { id: :xatu, level: 49 },
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj2_aggresive,
  pokemon: [
    { id: :goldeen, level: 6},
    { id: :finneon, level: 14},
    { id: :finneon, level: 21},
    { id: :lumineon, level: 34},
    { id: :lumineon, level: 43},
    { id: :lumineon, level: 49},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj2_wimpod,
  pokemon: [
    { id: :wimpod, level: 6},
    { id: :wimpod, level: 14},
    { id: :wimpod, level: 21},
    { id: :golisopod, level: 34}, # Not used
    { id: :golisopod, level: 43}, # Not used
    { id: :golisopod, level: 49}, # Not used
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj2_golisopod,
  pokemon: [
    { id: :wimpod, level: 6}, # Not used
    { id: :wimpod, level: 14},# Not used
    { id: :wimpod, level: 21},# Not used
    { id: :golisopod, level: 34},
    { id: :golisopod, level: 43},
    { id: :golisopod, level: 49},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj3_timburr,
  pokemon: [
    { id: :timburr, level: 6},
    { id: :timburr, level: 14},
    { id: :timburr, level: 21},
    { id: :gurdurr, level: 34},
    { id: :gurdurr, level: 43},
    { id: :conkeldurr, level: 49},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj4_karrablast,
  pokemon: [
    { id: :karrablast, level: 6},
    { id: :karrablast, level: 14},
    { id: :karrablast, level: 21},
    { id: :escavalier, level: 34},
    { id: :escavalier, level: 43},
    { id: :escavalier, level: 49},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj4_burmy,
  pokemon: [
    { id: :burmy, level: 8, form: 1},
    { id: :burmy, level: 16, form: 1},
    { id: :wormadam, level: 21, form: 1},
    { id: :wormadam, level: 34, form: 1},
    { id: :wormadam, level: 43, form: 1},
    { id: :wormadam, level: 49, form: 1},
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj5_mawile,
  pokemon: [
    { id: :mawile, level: 12},
    { id: :mawile, level: 18},
    { id: :mawile, level: 24},
    { id: :mawile, level: 38},
    { id: :mawile, level: 45},
    { id: :mawile, level: 55},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj5_machop,
  pokemon: [
    { id: :machop, level: 7},
    { id: :machop, level: 14},
    { id: :machop, level: 24},
    { id: :machoke, level: 38},
    { id: :machoke, level: 45},
    { id: :machamp, level: 55},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj6_joltik,
  pokemon: [
    { id: :joltik, level: 7},
    { id: :joltik, level: 14},
    { id: :joltik, level: 24},
    { id: :joltik, level: 38},
    { id: :galvantula, level: 45},
    { id: :galvantula, level: 55},
  ],
  behavior: :aggressive
)


RoamingPokemon.register(
  key: :dj6_geodude,
  pokemon: [
    { id: :geodude, level: 8, form: 1},
    { id: :geodude, level: 15, form: 1},
    { id: :geodude, level: 22, form: 1},
    { id: :graveler, level: 31, form: 1},
    { id: :graveler, level: 46, form: 1},
    { id: :golem, level: 55, form: 1},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj6_elekid,
  pokemon: [
    { id: :elekid, level: 8},
    { id: :elekid, level: 15},
    { id: :elekid, level: 22},
    { id: :electabuzz, level: 32}, # Not Used
    { id: :electabuzz, level: 46}, # Not Used
    { id: :electivire, level: 55}, # Not Used
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj6_electabuzz,
  pokemon: [
    { id: :elekid, level: 8}, # Not Used
    { id: :elekid, level: 15}, # Not Used
    { id: :elekid, level: 22}, # Not Used
    { id: :electabuzz, level: 32},
    { id: :electabuzz, level: 46},
    { id: :electivire, level: 55},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj7_pichu,
  pokemon: [
    { id: :pichu, level: 8},
    { id: :pikachu, level: 15},
    { id: :pikachu, level: 22},
    { id: :pikachu, level: 32},
    { id: :raichu, level: 46},
    { id: :raichu, level: 55},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj8_mankey,
  pokemon: [
    { id: :mankey, level: 11},
    { id: :mankey, level: 17},
    { id: :mankey, level: 25},
    { id: :primeape, level: 36},
    { id: :primeape, level: 46},
    { id: :primeape, level: 55},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj8_pancham,
  pokemon: [
    { id: :pancham, level: 8},
    { id: :pancham, level: 15},
    { id: :pancham, level: 23},
    { id: :pangoro, level: 33},
    { id: :pangoro, level: 43},
    { id: :pangoro, level: 54},
  ],
  behavior: :aggressive
)
RoamingPokemon.register(
  key: :dj10_trapinch,
  pokemon: [
    { id: :trapinch, level: 7},
    { id: :trapinch, level: 14},
    { id: :trapinch, level: 24},
    { id: :vibrava, level: 35 },
    { id: :vibrava, level: 42 },
    { id: :flygon, level: 54 },
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj10_rolycoly,
  pokemon: [
    { id: :rolycoly, level: 8},
    { id: :rolycoly, level: 15},
    { id: :carkol, level: 23},
    { id: :carkol, level: 33},
    { id: :coalossal, level: 43},
    { id: :coalossal, level: 54},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj11_ralts,
  pokemon: [
    { id: :ralts, level: 8},
    { id: :ralts, level: 15},
    { id: :kirlia, level: 23},
    { id: :kirlia, level: 33},
    { id: :gardevoir, level: 43},
    { id: :gardevoir, level: 54},
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj12_timburr,
  pokemon: [
    { id: :timburr, level: 8},
    { id: :timburr, level: 15},
    { id: :gurdurr, level: 23},
    { id: :gurdurr, level: 33},
    { id: :conkeldurr, level: 43},
    { id: :conkeldurr, level: 54},
  ],
  behavior: :aggressive
)


RoamingPokemon.register(
  key: :dj13_phantump,
  pokemon: [
    { id: :phantump, level: 7},
    { id: :phantump, level: 14},
    { id: :trevenant, level: 24}, # Not Used
    { id: :trevenant, level: 33}, # Not Used
    { id: :trevenant, level: 43}, # Not Used
    { id: :trevenant, level: 54}, # Not Used
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj13_trevenant,
  pokemon: [
    { id: :phantump, level: 7}, # Not Used
    { id: :phantump, level: 14}, # Not Used
    { id: :trevenant, level: 24},
    { id: :trevenant, level: 33},
    { id: :trevenant, level: 43},
    { id: :trevenant, level: 54},
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj15_sandile,
  pokemon: [
    { id: :sandile, level: 6, moves: [:sand_tomb, :leer, :hone_claws, :bite] },
    { id: :sandile, level: 14, moves: [:sand_tomb, :leer, :hone_claws, :bite] },
    { id: :sandile, level: 24, moves: [:sand_tomb, :dig, :leer, :bite] },
    { id: :krokorok, level: 33 },
    { id: :krokorok, level: 42 },
    { id: :krookodile, level: 54 },
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj16_ledyba,
  pokemon: [
    { id: :ledyba, level: 6},
    { id: :ledyba, level: 14},
    { id: :ledian, level: 24},
    { id: :ledian, level: 33 },
    { id: :ledian, level: 42 },
    { id: :ledian, level: 54 },
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj16_minccino,
  pokemon: [
    { id: :minccino, level: 7},
    { id: :minccino, level: 15},
    { id: :minccino, level: 24},
    { id: :cinccino, level: 33 },
    { id: :cinccino, level: 42 },
    { id: :cinccino, level: 54 },
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj18_taillow,
  pokemon: [
    { id: :taillow, level: 6},
    { id: :taillow, level: 15},
    { id: :swellow, level: 24},
    { id: :swellow, level: 34},
    { id: :swellow, level: 45 },
    { id: :swellow, level: 54 },
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj18_maractus,
  pokemon: [
    { id: :maractus, level: 6},
    { id: :maractus, level: 15},
    { id: :maractus, level: 24},
    { id: :maractus, level: 34},
    { id: :maractus, level: 45 },
    { id: :maractus, level: 54 },
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj19_garchomp,
  pokemon: [
    { id: :gible, level: 6},
    { id: :gible, level: 15},
    { id: :gible, level: 24},
    { id: :gabite, level: 35},
    { id: :gabite, level: 45 },
    { id: :garchomp, level: 54 },
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj20_trubbish,
  pokemon: [
    { id: :trubbish, level: 6},
    { id: :trubbish, level: 15},
    { id: :trubbish, level: 24},
    { id: :garbodor, level: 36},
    { id: :garbodor, level: 45 },
    { id: :garbodor, level: 54 },
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj21_panpour,
  pokemon: [
    { id: :panpour, level: 6},
    { id: :panpour, level: 15},
    { id: :panpour, level: 24},
    { id: :simipour, level: 35},
    { id: :simipour, level: 45 },
    { id: :simipour, level: 54 },
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj21_budew,
  pokemon: [
    { id: :budew, level: 8},
    { id: :budew, level: 17},
    { id: :roselia, level: 26},
    { id: :roselia, level: 35},
    { id: :roselia, level: 45 },
    { id: :roserade, level: 54 },
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj21_pineco,
  pokemon: [
    { id: :pineco, level: 11},
    { id: :pineco, level: 20},
    { id: :forretress, level: 30},
    { id: :forretress, level: 37},
    { id: :forretress, level: 45},
    { id: :forretress, level: 54},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj23_carvanha,
  pokemon: [
    { id: :carvanha, level: 7},
    { id: :carvanha, level: 15},
    { id: :carvanha, level: 26},
    { id: :sharpedo, level: 36},
    { id: :sharpedo, level: 46},
    { id: :sharpedo, level: 54},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj2_feebas,
  pokemon: [
    { id: :feebas, level: 9},
    { id: :feebas, level: 19},
    { id: :feebas, level: 28},
    { id: :milotic, level: 37},
    { id: :milotic, level: 47},
    { id: :milotic, level: 56},
  ],
  behavior: :fleeing
)

RoamingPokemon.register(
  key: :dj2_nidoqueen,
  pokemon: [
    { id: :nidoranf, level: 9},
    { id: :nidorina, level: 19},
    { id: :nidorina, level: 28},
    { id: :nidorina, level: 37},
    { id: :nidoqueen, level: 47},
    { id: :nidoqueen, level: 56},
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj25_luxray,
  pokemon: [
    { id: :shinx, level: 8, moves: [:fire_fang] },
    { id: :luxio, level: 16, moves: [:fire_fang] },
    { id: :luxio, level: 26, moves: [:fire_fang] },
    { id: :luxray, level: 36, moves: [:fire_fang] },
    { id: :luxray, level: 44, moves: [:fire_fang] },
    { id: :luxray, level: 51, moves: [:fire_fang] },
  ],
  behavior: :aggressive
)

RoamingPokemon.register(
  key: :dj25_cranidos,
  pokemon: [
    { id: :cranidos, level: 7},
    { id: :cranidos, level: 14},
    { id: :cranidos, level: 24},
    { id: :cranidos, level: 33},
    { id: :rampardos, level: 41},
    { id: :rampardos, level: 47},
  ],
  behavior: :aggressive
)