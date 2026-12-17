Battle::Scene.register_event(:logic_init) do |scene|
  $bag.locked = true
  scene.logic.bank_effects[0].add(Battle::Effects::SkipTurn.new(scene.logic, scene.logic.battler(0, 0), 3))
end
Battle::Scene.register_event(:battle_begin) do |scene|
  scene.show_message(ext_text(1, 28))
end
# Register trainer dialog event
# This kind of event is called after player made a choice and right before AI make any choice
# Don't forget to call scene.visual.lock otherwise you might get some troubles!
#
# In this example we'll make the enemy trainer say something on 1st turn
Battle::Scene.register_event(:battle_turn_end) do |scene|
  # Réapplique le skip au Pokémon actuellement actif
  unless $game_temp.battle_turn >= 3
    scene.logic.bank_effects[0].add(
      Battle::Effects::SkipTurn.new(scene.logic, scene.logic.battler(0, 0), 1)
    )
  end
  next if $game_temp.battle_turn != 3

  scene.show_message(ext_text(1, 29))
  $bag.locked = false
end

