# Register init logic event
# This kind of event will be called before the scene actually transition,
# the goal if that event is to setup the logic the way you want.
#
# In this example, we will setup light screen & reflect on AI side with infinite amount of turns
Battle::Scene.register_event(:logic_init) do |scene|
  ability = Battle::Effects::Ability.new(scene.logic, scene.logic.battler(0, 0), :nidokingintro)
  scene.logic.battler(0, 0).effects.add(ability)  
end

# Register pre battle begin event
# This kind of event will be called just after the "Trainer wants to battle" message,
# if the transition supports it
# In this kind of event, you can show some pre-battle dialogs or anything else you want.
# Don't forget to call scene.visual.lock otherwise you might get some troubles!
#
# In this example we'll show the 1st AI and make it says something
Battle::Scene.register_event(:pre_battle_begin) do |scene|
  Audio.se_play('audio/se/walkie_talkie_se', 200, 100)
  $scene.message_window.nameskin_overwrite = 'm_23'
  $scene.message_window.windowskin_overwrite = 'm_23'
  messages = [
    '36, 15',
  ]

  scene.show_message(*messages)
end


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


Battle::Scene.register_event(:after_action_dialog) do |scene, launcher, move|
  $scene.message_window.nameskin_overwrite = 'm_23'
  $scene.message_window.windowskin_overwrite = 'm_23'
  messages = [
    '36, 16',
  ]

  scene.show_message(*messages)
  #Battle::Actions::Flee.new(scene.logic, scene.logic.battler(0, 0))
  flee_action = Battle::Actions::Flee.new(scene, scene.logic.battler(0, 0))
  def flee_action.execute(from_scene = false)
    if from_scene
      execute_from_scene
    elsif @scene.logic.switch_handler.can_switch?(@target)
      @scene.logic.battle_result = @target.bank == 0 ? 1 : 3
      @scene.next_update = :battle_end
    end
  end
  flee_action.execute
  battler_s = scene.visual.battler_sprite(0,0)
  battler_s.flee_animation
  scene.visual.wait_for_animation
  scene.next_update = :battle_end
end