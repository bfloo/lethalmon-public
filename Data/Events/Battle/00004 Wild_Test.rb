# Register battle begin event
# This kind of event will be called right after everyone sent out their Pokémon and
# just before the player makes the first choice.
# In this kind of event, you can show some pre-battle dialogs or anything else you want.
# Don't forget to call scene.visual.lock otherwise you might get some troubles!
#
# In this example we'll show the 1st AI and make it says something
Battle::Scene.register_event(:battle_begin) do |scene|
  battler = scene.logic.battler(1, 0)
  scene.visual.show_stat_animation(battler, 1)
  PFM::Text.set_variable('[POKEMON]', scene.logic.battler(1, 0).name)
  messages = [
    "24, 14 Le Pokémon sauvage semble surpuissant !",
  ]
  scene.show_message(*messages)
  stats = [0, 1, 2, 3, 4]
  stats.each do |stat|
    battler.set_stat_stage(stat, 1)
  end
end


