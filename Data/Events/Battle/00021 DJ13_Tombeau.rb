# Register battle begin event
# This kind of event will be called right after everyone sent out their Pokémon and
# just before the player makes the first choice.
# In this kind of event, you can show some pre-battle dialogs or anything else you want.
# Don't forget to call scene.visual.lock otherwise you might get some troubles!
#
# In this example we'll show the 1st AI and make it says something
Battle::Scene.register_event(:battle_begin) do |scene|
  PFM::Text.set_variable('[POKEMON]', scene.logic.battler(1,0).name)
  messages = [
    "38, 14 [POKEMON] est très revanchard !",
  ]
  scene.show_message(*messages)
  stats = [:atk, :ats]
  stats.each do |stat|
    scene.logic.stat_change_handler.stat_change_with_process(stat, 2, scene.logic.battler(1,0))
  end
end

