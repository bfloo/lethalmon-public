module  MonotypePool
  module_function
  # Définition des pools de Pokémon par nombre de badges
  # Chaque entrée correspond au pool de Pokémon possible pour un nombre donné de badges
  # Exemple : 0 badge → Pokémon de départ, 8 badges → Pokémon puissants
  FIRE_POOL = {
    0 => [:vulpix, :ponyta, :magby, :slugma, :scorbunny, :litleo, :salandit, :sizzlipede, :numel, :litwick, :houndour],
    1 => [:vulpix, :ponyta, :magby, :slugma, :scorbunny, :litleo, :salandit, :sizzlipede, :numel, :litwick, :houndour],
    2 => [:vulpix, :ponyta, :magby, :slugma, :raboot, :litleo, :salandit, :centiskorch, :numel, :litwick, :houndoom],
    3 => [:ninetales, :ponyta, :magmar, :slugma, :raboot, :pyroar, :salazzle, :centiskorch, :camerupt, :litwick, :houndoom], # 34 a 36
    4 => [:ninetales, :rapidash, :magmar, :magcargo, :cinderace, :pyroar, :salazzle, :centiskorch, :camerupt, :lampent, :houndoom],
    5 => [:ninetales, :rapidash, :magmortar, :magcargo, :cinderace, :pyroar, :salazzle, :centiskorch, :camerupt, :lampent, :houndoom]
  }
  GHOST_POOL = {
    0 => [:misdreavus, :shuppet, :duskull, :yamask, :sinistea, :honedge, :frillish, :litwick, :phantump, :pumpkaboo, :gastly, :drifloon],
    1 => [:misdreavus, :shuppet, :duskull, :yamask, :sinistea, :honedge, :frillish, :litwick, :phantump, :pumpkaboo, :gastly, :drifloon],
    2 => [:misdreavus, :shuppet, :duskull, :yamask, :sinistea, :honedge, :frillish, :litwick, :phantump, :pumpkaboo, :haunter, :drifloon],
    3 => [:mismagius, :banette, :duskull, :yamask, :polteageist, :doublade, :jellicent, :litwick, :trevenant, :gourgeist, :haunter, :drifblim], # 34 a 36
    4 => [:mismagius, :banette, :dusclops, :cofagrigus, :polteageist, :doublade, :jellicent, :lampent, :trevenant, :gourgeist, :haunter, :drifblim],
    5 => [:mismagius, :banette, :dusknoir, :cofagrigus, :polteageist, :aegislash, :jellicent, :chandelure, :trevenant, :gourgeist, :gengar, :drifblim]
  }
  ROCK_POOL = {
    0 => [:nosepass, :bonsly, :roggenrola, :rockruff, :rolycoly, :aron, :geodude, :onix, :rhyhorn, :larvitar], # 4 a 7
    1 => [:nosepass, :bonsly, :roggenrola, :rockruff, :rolycoly, :aron, :geodude, :onix, :rhyhorn, :larvitar], # 12 a 16
    2 => [:nosepass, :sudowoodo, :boldore, :rockruff, :carkol, :aron, :graveler, :onix, :rhyhorn, :larvitar], # 23 a 27
    3 => [:probopass, :sudowoodo, :boldore, :rockruff, :coalossal, :lairon, :graveler, :onix, :rhyhorn, :pupitar], # 34 a 36
    4 => [:probopass, :sudowoodo, :gigalith, :lycanroc, :coalossal, :lairon, :golem, :onix, :rhydon, :pupitar],
    5 => [:probopass, :sudowoodo, :gigalith, :lycanroc, :coalossal, :aggron, :golem, :steelix, :rhyperior, :tyranitar]
  }
  FAIRY_POOL = {
    0 => [:cleffa, :togepi, :snubbull, :flabebe, :spritzee, :swirlix, :igglybuff, :azurill, :ralts, :mime_jr, :impidimp], # 4 a 7
    1 => [:clefairy, :togepi, :snubbull, :flabebe, :spritzee, :swirlix, :jigglypuff, :marill, :ralts, :mime_jr, :impidimp], # 12 a 16
    2 => [:clefairy, :togetic, :granbull, :floette, :spritzee, :swirlix, :jigglypuff, :azumarill, :kirlia, :mime_jr, :impidimp], # 23 a 27
    3 => [:clefairy, :togetic, :granbull, :floette, :aromatisse, :slurpuff, :jigglypuff, :azumarill, :gardevoir, :mr_mime, :morgrem], # 34 a 36
    4 => [:clefable, :togetic, :granbull, :florges, :aromatisse, :slurpuff, :jigglypuff, :azumarill, :gardevoir, :mr_mime, :morgrem],
    5 => [:clefable, :togekiss, :granbull, :florges, :aromatisse, :slurpuff, :jigglypuff, :azumarill, :gardevoir, :mr_mime, :grimmsnarl] #TODO
  }
  POISON_POOL = {
    0 => [:ekans, :grimer, :gulpin, :trubbish, :tentacool, :toxel, :weedle, :spinarak, :venipede, :bulbasaur, :budew, :zubat], # 4 a 7
    1 => [:ekans, :grimer, :gulpin, :trubbish, :tentacool, :toxel, :kakuna, :spinarak, :venipede, :bulbasaur, :roselia, :zubat], # 12 a 16
    2 => [:arbok, :grimer, :swalot, :trubbish, :tentacool, :toxel, :beedrill, :ariados, :whirlipede, :ivysaur, :roselia, :golbat], # 23 a 27
    3 => [:arbok, :grimer, :swalot, :trubbish, :tentacruel, :toxtricity, :beedrill, :ariados, :scolipede, :ivysaur, :roselia, :golbat], # 34 a 36
    4 => [:arbok, :muk, :swalot, :garbodor, :tentacruel, :toxtricity, :beedrill, :ariados, :scolipede, :venusaur, :roselia, :golbat],
    5 => [:arbok, :muk, :swalot, :garbodor, :tentacruel, :toxtricity, :beedrill, :ariados, :scolipede, :venusaur, :roserade, :crobat]
  }
  ELECTRIC_POOL = {
    0 => [:voltorb, :elekid, :blitzle, :tynamo, :yamper, :magnemite, :chinchou, :joltik, :helioptile, :morpeko], # 4 a 7
    1 => [:voltorb, :elekid, :blitzle, :tynamo, :yamper, :magnemite, :chinchou, :joltik, :helioptile, :morpeko], # 12 a 16
    2 => [:voltorb, :elekid, :blitzle, :tynamo, :yamper, :magnemite, :chinchou, :joltik, :helioptile, :morpeko], # 23 a 27
    3 => [:voltorb, :electabuzz, :zebstrika, :eelektrik, :boltund, :magneton, :lanturn, :joltik, :heliolisk, :morpeko], # 34 a 36
    4 => [:electrode, :electabuzz, :zebstrika, :eelektrik, :boltund, :magneton, :lanturn, :galvantula, :heliolisk, :morpeko],
    5 => [:electrode, :electivire, :zebstrika, :eelektross, :boltund, :magnezone, :lanturn, :galvantula, :heliolisk, :morpeko] #TODO
  }

  # Tire un Pokémon aléatoire selon le nombre de badges
  def random_pokemon(pool_type)
    badge_count = $game_variables[988] || 0
    pool = pool_type[badge_count] || pool_type[pool_type.keys.max]
    result = pool.sample
    puts "result = #{result}"
    return result
  end
end