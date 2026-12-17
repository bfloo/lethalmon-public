module  WildGauntlet
  module_function
  # Définition des pools de Pokémon par nombre de badges
  # Chaque entrée correspond au pool de Pokémon possible pour un nombre donné de badges
  # Exemple : 0 badge → Pokémon de départ, 8 badges → Pokémon puissants
  POOLS = {
    0 => [:pikachu, :clefairy, :nidoranf, :nidoranm, :zubat, :diglett, :poliwag, :machop, :geodude, :ponyta, :magnemite, :igglybuff, :mareep, :pineco, :snubbull, :slugma, :tyrogue, :torchic, :zigzagoon, :wurmple, :azurill, :cacnea, :piplup, :shinx, :cherubi, :chingling, :snivy, :lillipup, :pidove, :zorua, :pawniard, :pancham, :honedge, :spritzee, :goomy, :hatenna],
    1 => [:scyther, :gible, :pikachu, :clefairy, :nidorina, :nidorino, :zubat, :diglett, :poliwag, :machop, :geodude, :ponyta, :magnemite, :jigglypuff, :flaaffy, :pineco, :snubbull, :slugma, :tyrogue, :torchic, :zigzagoon, :dustox, :beautifly, :marill, :cacnea, :piplup, :shinx, :cherubi, :chingling, :snivy, :herdier, :pidove, :zorua, :pawniard, :pancham, :honedge, :spritzee, :goomy, :hatenna],
    2 => [:scyther, :gible, :pikachu, :clefairy, :nidorina, :nidorino, :golbat, :dugtrio, :poliwhirl, :machoke, :graveler, :ponyta, :magnemite, :jigglypuff, :flaaffy, :pineco, :granbull, :slugma, :tyrogue, :combusken, :linoone, :dustox, :beautifly, :marill, :cacnea, :prinplup, :luxio, :cherrim, :chingling, :servine, :herdier, :tranquill, :zorua, :pawniard, :pancham, :honedge, :spritzee, :goomy, :hatenna],
    3 => [:scyther, :gible, :pikachu, :clefairy, :nidorina, :nidorino, :crobat, :dugtrio, :poliwhirl, :machoke, :graveler, :rapidash, :magneton, :jigglypuff, :ampharos, :forretress, :granbull, :magcargo, :tyrogue, :combusken, :linoone, :dustox, :beautifly, :azumarill, :cacturne, :prinplup, :luxray, :cherrim, :chimecho, :servine, :stoutland, :unfezant, :zoroark, :pawniard, :pangoro, :doublade, :aromatisse, :goomy, :hattrem], # 34 a 36
    4 => [:scizor, :gabite, :raichu, :clefable, :nidorina, :nidorino, :crobat, :dugtrio, :poliwrath, :machamp, :golem, :rapidash, :magneton, :jigglypuff, :ampharos, :forretress, :granbull, :magcargo, :tyrogue, :blaziken, :linoone, :dustox, :beautifly, :azumarill, :cacturne, :empoleon, :luxray, :cherrim, :chimecho, :serperior, :stoutland, :unfezant, :zoroark, :bisharp, :pangoro, :doublade, :aromatisse, :sliggoo, :hattrem], #41 à 43
    5 => [:scizor, :garchomp, :raichu, :clefable, :nidoqueen, :nidoking, :crobat, :dugtrio, :poliwrath, :machamp, :golem, :rapidash, :magnezone, :jigglypuff, :ampharos, :forretress, :granbull, :magcargo, :tyrogue, :blaziken, :linoone, :dustox, :beautifly, :azumarill, :cacturne, :empoleon, :luxray, :cherrim, :chimecho, :serperior, :stoutland, :unfezant, :zoroark, :bisharp, :pangoro, :aegislash, :aromatisse, :goodra, :hatterene] #TODO
  }


  # Tire un Pokémon aléatoire selon le nombre de badges
  def random_pokemon
    badge_count = $game_variables[988] || 0
    pool = POOLS[badge_count] || POOLS[POOLS.keys.max]
    return pool.sample
  end
end

class Interpreter
  def gauntlet_fight
    badges = $game_variables[988] || 0

    base_levels = {
      0 => 4,
      1 => 12,
      2 => 22,
      3 => 31,
      4 => 39,
      5 => 47
    }

    base_level = base_levels.fetch(badges, base_levels.values.last)
    team_size = rand(3..12)
    p team_size

    # Génération de l’équipe ennemie
    enemy_party = Array.new(team_size) do |i|
      db_symbol = WildGauntlet.random_pokemon
      level = base_level + i
      PFM::Pokemon.generate_from_hash(id: db_symbol, level: level)
    end

    bi = Battle::Logic::BattleInfo.new

    player_party, player_name, player_class, player_battler, player_bag = bi.player_basic_info
    first_alive = player_party.find(&:alive?)
    bi.add_party(0, [first_alive], player_name, player_class, player_battler, player_bag)

    bi.battle_id = 0
    bi.add_party(1, enemy_party, nil, nil, nil, nil, nil, 3)

    $game_temp.battle_can_lose = true unless player_party.count(&:alive?) == 1
    $scene.call_scene(Battle::Scene, bi)
  end
end