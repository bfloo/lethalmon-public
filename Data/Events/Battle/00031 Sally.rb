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

  Audio.bgm_play("audio/bgm/SwSh 060 Battle! (Final Gym Leader)", 100, 100)
  scene.show_event_message("56, 17 :[name=Sally]:Je crois bien que mon thé du matin commence enfin à faire effet ! Es-tu prêt à passer aux choses sérieuses ?")
end