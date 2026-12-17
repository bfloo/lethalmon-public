# Register after action dialog event
# This kind of event is called right after all the actions got executed but right before ai send out Pokemon after KO
# Don't forget to call scene.visual.lock otherwise you might get some troubles!
#
# In this example, I'll wait that the 1st AI party has no more Pokemon to switch and make the enemy say something about it
Battle::Scene.register_event(:battle_turn_end) do |scene|
  next if scene.logic.alive_battlers_without_check(1).size > 1
  next if scene.instance_variable_get(:@event_last_dialog_executed)

  scene.instance_variable_set(:@event_last_dialog_executed, true)
  #

  Audio.bgm_play("audio/bgm/BW 145 Victory Lies Before You!", 100, 100)
  scene.show_event_message("57, 22 :[name=Violette]:Toi et tes Pokémon m'avez fait découvrir une toute nouvelle profondeur de champ ! Fantastique ! Tout simplement fantastique !")
end