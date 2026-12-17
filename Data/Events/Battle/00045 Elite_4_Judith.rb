Battle::Scene.register_event(:logic_init) do |scene|
  scene.logic.battle_info.vs_type.times do |position|
    scene.logic.add_position_effect(Battle::Effects::PerishSongCustom.new(scene.logic, 0, position))
  end
end

# Register pre battle begin event
# This kind of event will be called just after the "Trainer wants to battle" message,
# if the transition supports it
# In this kind of event, you can show some pre-battle dialogs or anything else you want.
# Don't forget to call scene.visual.lock otherwise you might get some troubles!
#
# In this example we'll show the 1st AI and make it says something
Battle::Scene.register_event(:pre_battle_begin) do |scene|
  scene.show_message("69, 53 :[name=Judith]:Le glas retentit. Le compte à rebours commence.")
  scene.show_message("69, 54 Un Requiem retentit sur votre équipe ! Le compteur est lancé, mettez K.O. un Pokémon adverse pour le réinitialisé !")
end