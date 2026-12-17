class Interpreter
  # Démarre le timer d'exploration (var 996 × 2 s)
  def start_dungeon_timer
    DungeonTimer.start
  end

  # Arrête le timer sans conclure l'exploration
  def stop_dungeon_timer
    DungeonTimer.stop
  end

  # @return [Integer] secondes restantes (0 si le timer ne tourne pas)
  def dungeon_timer_remaining
    return 0 unless DungeonTimer.active?

    return DungeonTimer.remaining_seconds
  end

  # @return [Boolean]
  def dungeon_timer_active?
    return DungeonTimer.active?
  end

  # Ajoute du temps au timer (négatif pour en retirer)
  # @param seconds [Integer]
  def add_dungeon_time(seconds)
    DungeonTimer.add_time(seconds)
  end
end
