# When an error happens during a battle, Yuki::EXC.run writes battle.dat through dot_25_battle_reproduction, which
# calls $game_map.begin_save (removes @map, @events, @passages... from $game_map) and replaces the game state's
# game_temp, but never calls $game_map.end_save nor restores game_temp.
#
# The error may come from a Call Script (eval_script catches it, sets $scene = nil and lets the frame go on): the rest
# of Scene_Map#update_map_logic then runs on a $game_map without @map -> a second crash
# "undefined method `width' for nil" from $game_player.update (Game_Map#valid?), reported as another crash.
#
# Fix: give $game_map and game_temp back once battle.dat is written, like GamePlay::Save does after saving.
module FixBattleReproductionRemovesMap
  def dot_25_battle_reproduction(scene)
    game_temp = PFM.game_state.game_temp
    $TMP_MAP_DATA = nil
    super
  ensure
    $game_map.end_save if $TMP_MAP_DATA
    PFM.game_state.game_temp = game_temp
  end
end

Yuki::EXC.singleton_class.prepend(FixBattleReproductionRemovesMap)
