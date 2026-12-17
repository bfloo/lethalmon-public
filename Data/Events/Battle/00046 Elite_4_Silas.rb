Battle::Scene.register_event(:logic_init) do |scene|
  scene.logic.add_bank_effect(Battle::Effects::FavourableWeatherCustom.new(scene.logic, 1, 0))
end

# Register pre battle begin event
# This kind of event will be called just after the "Trainer wants to battle" message,
# if the transition supports it
# In this kind of event, you can show some pre-battle dialogs or anything else you want.
# Don't forget to call scene.visual.lock otherwise you might get some troubles!
#
# In this example we'll show the 1st AI and make it says something
Battle::Scene.register_event(:pre_battle_begin) do |scene|
  scene.show_message("69, 36 :[name=Silas]:Mes Pokémon s'adaptent à n'importe quelle condition. Mauvaise nouvelle pour toi... On va combattre dans nos environnements préférés !")
  scene.show_message("69, 37 Les conditions météo et le terrain changent selon le Pokémon envoyé par Silas !")
end