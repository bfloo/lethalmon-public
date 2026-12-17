# DJ28 (map 126) : Pokémon et Pokéballs qui apparaissent autour du joueur.
# Modifiable à la main.
# Format des espèces : celui de la pêche. :espece ou [:espece, options], options : from: N (à partir de
# N badges), N => :evolution (ou nil pour disparaître), form: 1 ou [0, 1], rate: poids dans le tier.
# Tier avec time: :day (7 h – 19 h) ou :night (19 h – 7 h) : ne sort qu'à ce moment de la journée.
DungeonSpawns.register(
  map_id: 126,
  spawn_radius: 12, min_distance: 2, despawn_radius: 18,
  min_spacing: 2,
  player_zone_weight: 8,
  max_pokemon: 9, spawn_chance: 25,
  water: { max: 5 },
  lifetime: 30..45, fade_frames: 30,
  levels: [5..7, 14..16, 22..24, 34..37, 42..45, 49..51], battle_id: 1,
  shiny_rate: 256, shiny_se: 'shiny_se_arceus',
  wander: { frequency: 3, speed: 2 },
  require_timer: true,
  balls: { max: 1, spawn_chance: 3, lifetime: 90..150, charset: 'fx-Pokeball' },
  # Orbes de Spiritomb (nuit, 1 à la fois) : 10 orbes dans le sac = un Spiritomb apparaît quelque part, et son combat les consomme
  orbs: { max: 1, spawn_chance: 10, lifetime: 40..70, charset: 'fx-spiritomb-orb', item: :spiritomb_orb },
  spiritomb: { species: :spiritomb, item: :spiritomb_orb, cost: 10, spawn_chance: 15, lifetime: 60..90 },
  day_cycle: { start_hour: 12, start_minute: 0, day_length: 180 },
  zones: [
    # Sable · terrain 0 : Sabelette/Sablaireau, Goélise/Bekipan, Krabby/Krabboss, Kraknoix/Vibraninf, Météno, Taupiqueur/Triopikeur, Bacabouh/Trépassable, Chovsourir/Rhinolove, Dunaja/Dunaconda, Concombaffe, Azurill/Marill/Azumarill, Noeunoeuf/Noadkoko
    { system_tag: :TSand, terrain_tag: 0, level_bonus: -2, tiers: [
      { weight: 100, species: [[:sandshrew, 2 => :sandslash], [:wingull, 3 => :pelipper], [:krabby, 3 => :kingler]] },
      { weight: 25, time: :night, species: [[:trapinch, 4 => :vibrava], [:minior, from: 1]] },
      { weight: 75, time: :night, species: [[:diglett, 2 => :dugtrio], [:sandygast, 4 => :palossand], [:woobat, 4 => :swoobat]] },
      { weight: 75, time: :day, species: [[:diglett, form: 1, 2 => :dugtrio], [:silicobra, 3 => :sandaconda]] },
      { weight: 25, time: :day, species: [[:pyukumuku, from: 1], [:azurill, 1 => :marill, 2 => :azumarill], [:exeggcute, 5 => [:exeggutor, 1]]] }
    ] },
    # Sable mouillé · terrain 0 : Corayon
    { system_tag: :TWetSand, terrain_tag: 0, tiers: [
      { weight: 1, time: :day, species: [:corsola] },
      { weight: 1, time: :night, species: [[:corsola, form: 1]] },
      { weight: 20, species: [] }
    ] },
    # BridgeUD · terrain 0 : Brindibou/Efflèche, Archéduc
    { system_tag: :BridgeUD, terrain_tag: 0, tiers: [
      { weight: 10, species: [[:rowlet, 2 => :dartrix, 3 => nil]] },
      { weight: 10, time: :night, species: [[:decidueye, from: 3]] },
      { weight: 10, time: :day, species: [[:decidueye, form: 1, from: 3]] },
      { weight: 60, species: [] }
    ] },
    # Sable · terrain 1 : Mascaïman/Escroco/Crocorible, Cacnea/Cacturne, Balbuto/Kaorine, Miaouss/Berserkatt, Nodulithe/Géolithe, Gigalithe, Cornèbre, Vostourno/Vaututrice, Hélionceau/Némélios, Maracachi, Galvaran/Iguolta, Makuhita/Hariyama, Grimalin/Fourbelin/Angoliath, Strassie, Amagara/Dragmara, Griknot/Carmache/Carchacrok, Dolman, Ptyranidur/Rexillius
    { system_tag: :TSand, terrain_tag: 1, tiers: [
      { weight: 100, species: [[:sandile, 2 => :krokorok, 4 => :krookodile], [:cacnea, 2 => :cacturne], [:baltoy, 3 => :claydol], [:meowth, form: 2, 2 => [:perrserker, 0]], [:roggenrola, 2 => :boldore], [:gigalith, from: 5]] },
      { weight: 45, time: :night, species: [:murkrow, [:vullaby, 3 => :mandibuzz], [:litleo, 3 => :pyroar]] },
      { weight: 45, time: :day, species: [:maractus, [:helioptile, 4 => :heliolisk], [:makuhita, 2 => :hariyama]] },
      { weight: 25, time: :night, species: [[:impidimp, 2 => :morgrem, 4 => :grimmsnarl], :carbink, [:amaura, 4 => :aurorus]] },
      { weight: 7, species: [[:gible, 2 => :gabite, 5 => :garchomp]] },
      { weight: 25, time: :day, species: [:stonjourner, :carbink, [:tyrunt, 4 => :tyrantrum]] }
    ] },
    # Sable · terrain 2 : Larvibule/Chrysapile/Lucanon, Sovkipou/Sarmuraï, Guérilande, Otaquin/Otarlette/Oratoria, Minisange/Bleuseille/Corvaillus
    { system_tag: :TSand, terrain_tag: 2, level_bonus: 2, tiers: [
      { weight: 100, species: [[:grubbin, 1 => :charjabug, 2 => :vikavolt], [:wimpod, 2 => :golisopod]] },
      { weight: 60, time: :day, species: [:comfey] },
      { weight: 10, species: [[:popplio, 1 => :brionne, 3 => :primarina]] },
      { weight: 10, time: :night, species: [[:rookidee, 1 => :corvisquire, 3 => :corviknight]] }
    ] },
    # Route · terrain 1 : Quartermac, Gouroutan, Picassaut/Piclairon/Bazoucan, Kecleon, Insécateur, Tropius, Yanma/Yanmega, Plumeline, Ouistempo/Badabouin/Gorythmic
    { system_tag: :Road, terrain_tag: 1, level_bonus: 2, tiers: [
      { weight: 100, species: [:passimian, :oranguru, [:pikipek, 1 => :trumbeak, 2 => :toucannon], :kecleon, :scyther, [:tropius, from: 1], [:yanma, 2 => :yanmega]] },
      { weight: 30, time: :day, species: [[:oricorio, form: [1, 2]]] },
      { weight: 30, time: :night, species: [[:oricorio, form: [0, 3]]] },
      { weight: 5, species: [[:grookey, 1 => :thwackey, 3 => :rillaboom]] }
    ] },
    # Route · terrain 0 : Tournicoton/Blancoton, Verpom/Pomdrapi, Dratatin, Étourmi/Étourvol/Étouraptor, Lixy/Luxio/Luxray, Spinda, Morphéo, Wimessir, Canarticho, Scarhino, Canarticho/Palarticho, Fantominus/Spectrum, Mimigal/Migalos, Chinchidou, Tournegrin/Héliatronc
    { system_tag: :Road, terrain_tag: 0, tiers: [
      { weight: 100, species: [[:gossifleur, 2 => :eldegoss], [:applin, 4 => :flapple], [:appletun, from: 4], [:starly, 1 => :staravia, 3 => :staraptor], [:shinx, 1 => :luxio, 3 => :luxray]] },
      { weight: 10, species: [:spinda, :castform] },
      { weight: 20, time: :day, species: [:indeedee, :farfetch_d] },
      { weight: 20, time: :night, species: [:heracross, [:farfetch_d, form: 1, 3 => [:sirfetchd, 0]]] },
      { weight: 50, time: :night, species: [[:gastly, 2 => :haunter], [:spinarak, 2 => :ariados]] },
      { weight: 50, time: :day, species: [:minccino, [:sunkern, 4 => :sunflora]] }
    ] },
    # Grotte · terrain 0 : Crabicoque/Crabaraque, Rototaupe, Galekid/Galegon/Galeking, Rhinocorne/Rhinoféros, Airmure, Solaroc, Riolu/Lucario, Toudoudou/Rondoudou, Séléroc, Korillon/Éoko, Mélo/Mélofée
    { system_tag: :TCave, terrain_tag: 0, tiers: [
      { weight: 100, species: [[:dwebble, 3 => :crustle], :drilbur, [:aron, 2 => :lairon, 5 => :aggron]] },
      { weight: 25, species: [[:rhyhorn, 3 => :rhydon], [:skarmory, from: 1]] },
      { weight: 40, time: :day, species: [[:solrock, from: 1], [:riolu, 4 => :lucario], [:igglybuff, 1 => :jigglypuff]] },
      { weight: 40, time: :night, species: [[:lunatone, from: 1], [:chingling, 4 => :chimecho], [:cleffa, 1 => :clefairy]] }
    ] },
    # Grotte · terrain 1 : Racaillou/Gravalanch, Manzaï/Simularbre, Limagma/Volcaropod, Spoink/Groret, Nosferapti/Nosferalto/Nostenfer, Tarsal/Kirlia, Roucool/Roucoups/Roucarnage, Scorplane, Frison
    { system_tag: :TCave, terrain_tag: 1, tiers: [
      { weight: 100, species: [[:geodude, form: 1, 3 => :graveler], [:bonsly, 2 => :sudowoodo], [:slugma, 3 => :magcargo]] },
      { weight: 40, time: :night, species: [[:spoink, 3 => :grumpig], [:zubat, 2 => :golbat, 4 => :crobat]] },
      { weight: 40, time: :day, species: [[:ralts, 3 => :kirlia], [:pidgey, 1 => :pidgeotto, 3 => :pidgeot]] },
      { weight: 20, species: [:gligar, :bouffalant] }
    ] },
    # Mer · tout terrain : Magicarpe, Coquiperl, Embrochet, Froussardine, Flingouste/Gamblast, Babimanta/Démanta, Rémoraid/Octillery, Qwilfish, Denticrisse, Tentacool/Tentacruel, Qwilfish/Qwilpik, Sinistrail, Viskuse/Moyade, Démanta, Bargantua, Paragruel, Léviator, Rosabyss, Serpang
    { system_tag: :TSea, tiers: [
      { weight: 120, species: [[:magikarp, 2 => nil], :clamperl, [:arrokuda, from: 2], [:wishiwashi, from: 2]] },
      { weight: 40, species: [[:clauncher, 3 => :clawitzer], [:mantyke, 4 => :mantine], [:remoraid, 2 => :octillery]] },
      { weight: 40, time: :day, species: [:qwilfish, :bruxish, [:tentacool, 3 => :tentacruel]] },
      { weight: 40, time: :night, species: [[:qwilfish, form: 1, 4 => [:overqwil, 0]], :dhelmise, [:frillish, 3 => :jellicent]] },
      { weight: 5, species: [:mantine, [:basculin, form: 2, 2 => nil], [:basculegion, form: [0, 1], from: 2]] },
      { weight: 30, species: [[:gyarados, from: 2], [:gorebyss, from: 2], [:huntail, from: 2]] }
    ] }
  ]
)
