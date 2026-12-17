=begin
module SpritesetMapStatsDungeon
  attr_reader :viewport2
  
  def update_sprites
    super
    update_stats_dungeon
  end
  
  def dispose_sprites
    dispose_stats_dungeon
    super
  end
  
  attr_accessor :stats_dungeon_ui
  
  def dispose_stats_dungeon
    return unless stats_dungeon_ui
    
    stats_dungeon_ui.dispose
    self.stats_dungeon_ui = nil
  end
  
  def update_stats_dungeon
    return unless stats_dungeon_ui
    
    stats_dungeon_ui.update
    
    if stats_dungeon_ui.done?
      dispose_stats_dungeon
      $game_switches[Yuki::Sw::Stats_Dungeon_Done] = true
    end
  end
end

Spriteset_Map.prepend(SpritesetMapStatsDungeon)


class Interpreter
  
  def explo_increment_dungeon
    $game_variables[127] += 1
    dungeon_finished = $game_variables[127]
    $game_variables[Yuki::Var::Honor_Level] += 1 if dungeon_finished % 5 == 0 && dungeon_finished.between?(5, 15)
  end
  
  # Affiche l'UI Stats Dungeon et bloque l'interpréteur jusqu'à ce que le joueur ferme l'UI
  def show_stats_dungeon
    # Première exécution : on crée l'UI
    unless $game_switches[Yuki::Sw::Stats_Dungeon_Done] == false && Scene_Map.from($scene).spriteset.stats_dungeon_ui
      explo_increment_dungeon
      spriteset = Scene_Map.from($scene).spriteset
      return if spriteset.stats_dungeon_ui
      
      $game_switches[Yuki::Sw::Stats_Dungeon_Done] = false
      spriteset.stats_dungeon_ui = UI::StatsDungeon.new(spriteset.viewport2)
    end
    
    # On bloque l'interpréteur tant que l'UI n'est pas fermée
    # Retourner true = "rejoue cette commande au prochain frame"
    return true unless $game_switches[Yuki::Sw::Stats_Dungeon_Done]
  end
  
  def dispose_stats_dungeon
    spriteset = Scene_Map.from($scene).spriteset
    spriteset.dispose_stats_dungeon
  end
end
=end