# Register init logic event
# This kind of event will be called before the scene actually transition,
# the goal if that event is to setup the logic the way you want.
#
# In this example, we will setup light screen & reflect on AI side with infinite amount of turns
Battle::Scene.register_event(:logic_init) do |scene|
  trick_room_effect = Battle::Effects::TrickRoom.new(scene.logic)
  trick_room_effect.counter = 9999
  scene.logic.terrain_effects.add(trick_room_effect)
end

# Register pre battle begin event
# This kind of event will be called just after the "Trainer wants to battle" message,
# if the transition supports it
# In this kind of event, you can show some pre-battle dialogs or anything else you want.
# Don't forget to call scene.visual.lock otherwise you might get some troubles!
#
# In this example we'll show the 1st AI and make it says something
Battle::Scene.register_event(:pre_battle_begin) do |scene|
  scene.show_message("69, 26 :[name=Pendral]:Nous combattrons à mon rythme, que cela te plaise ou non.")
  scene.show_message("69, 27 Une Distorsion permanente enveloppe sur le terrain ! Les Pokémon les plus lents frappent désormais en premier !")

end