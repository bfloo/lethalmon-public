# Celebi of the DJ28 altars (scripts/109 CelebiAltars)
# @note show_message, not show_event_message: there's no trainer sprite in this wild boss battle
Battle::Scene.register_event(:pre_battle_begin) do |scene|
  scene.show_message('51, 61')
end

# Celebi flees when the dungeon timer reaches 0 (scripts/107 DungeonTimer/004 BattleTimeOut.rb)
Battle::Scene.register_event(:dungeon_timer_expired) do |scene|
  scene.wild_foes_flee('51, 62')
end
