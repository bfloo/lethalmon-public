# Register init logic event
# This kind of event will be called before the scene actually transition,
# the goal if that event is to setup the logic the way you want.
#
# In this example, we will setup light screen & reflect on AI side with infinite amount of turns
Battle::Scene.register_event(:logic_init) do |scene|
  ability = Battle::Effects::Ability.new(scene.logic, scene.logic.battler(1, 0), :moodynoability)
  scene.logic.battler(1, 0).effects.add(ability)  
end