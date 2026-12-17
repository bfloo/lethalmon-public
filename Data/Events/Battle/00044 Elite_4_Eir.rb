# Register init logic event
# This kind of event will be called before the scene actually transition,
# the goal if that event is to setup the logic the way you want.
#
# In this example, we will setup light screen & reflect on AI side with infinite amount of turns
Battle::Scene.register_event(:logic_init) do |scene|
  scene.logic.bank_effects[1].add(Battle::Effects::AuroraVeil.new(scene.logic, 1, 0, Float::INFINITY))
end

# Register pre battle begin event
# This kind of event will be called just after the "Trainer wants to battle" message,
# if the transition supports it
# In this kind of event, you can show some pre-battle dialogs or anything else you want.
# Don't forget to call scene.visual.lock otherwise you might get some troubles!
#
# In this example we'll show the 1st AI and make it says something
Battle::Scene.register_event(:pre_battle_begin) do |scene|
  scene.show_message("69, 28 :[name=Eir]:Tes Pokémon rayonnent de vitalité. Mais dis-moi... qui veille sur cette lumière ? Ici, sous mon aurore, aucune ombre ne peut blesser ceux que je protège.")
  scene.show_message("69, 29 Un Voile Aurore permanent protège l'équipe adverse ! Ils subiront moins de dégâts !")
end