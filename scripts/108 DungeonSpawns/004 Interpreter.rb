class Interpreter
  # Lance le combat contre le Pokémon de l'event (Call Script des Pokémon apparus)
  def dungeon_spawn_battle
    @wait_count = 2 if DungeonSpawns.start_battle(@event_id)
  end

  # Ramasse l'orbe de l'event (Call Script des orbes de Spiritomb apparues)
  def dungeon_spawn_orb
    item = DungeonSpawns.orb_item
    pick_item(item, 1, true) if item
    if item && DungeonSpawns.spiritomb_threshold_reached?
      cry_pokemon(DungeonSpawns.spiritomb_species)
      message(ext_text(DungeonSpawns::TEXT_FILE, DungeonSpawns::TEXT_SPIRITOMB_ATTRACTED))
    end
    DungeonSpawns.mark_done(@event_id)
  end

  # Message de consommation des orbes, après le combat contre le Spiritomb (Call Script du Spiritomb)
  def dungeon_spawn_consumed
    text = DungeonSpawns.consumed_message
    message(text) if text
  end

  # Retire la Pokéball une fois ramassée (Call Script des Pokéballs apparues)
  def dungeon_spawn_collected
    DungeonSpawns.mark_done(@event_id)
  end
end
