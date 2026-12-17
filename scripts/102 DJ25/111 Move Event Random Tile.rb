class Interpreter
  # Téléporte un event sur une tuile aléatoire autour du joueur correspondant
  # au SystemTag donné (et optionnellement à un terrain_tag).
  # A utiliser dans un Call Script :
  #   move_event_to_random_tile(@event_id, :BridgeRL, 1)
  # @param event_id [Integer] id de l'event à déplacer (0 = event qui exécute le script, -1 = joueur)
  # @param system_tag [Integer, Symbol] SystemTag requis (ex: GameData::SystemTags::BridgeRL ou :BridgeRL)
  # @param terrain_tag [Integer, nil] terrain_tag requis (nil = ignoré, n'importe quel terrain_tag convient)
  # @param radius [Integer] rayon (en tuiles) autour du joueur
  # @return [Boolean] true si une tuile valide a été trouvée (sinon l'event ne bouge pas)
  def move_event_to_random_tile(event_id, system_tag, terrain_tag = nil, radius = 5)
    system_tag = GameData::SystemTags.const_get(system_tag) if system_tag.is_a?(Symbol)
    px = $game_player.x
    py = $game_player.y
    candidates = []
    (px - radius).upto(px + radius) do |x|
      (py - radius).upto(py + radius) do |y|
        next if x == px && y == py
        next if (x - px)**2 + (y - py)**2 > radius**2
        next unless $game_map.system_tag_here?(x, y, system_tag)
        next unless terrain_tag.nil? || $game_map.terrain_tag(x, y) == terrain_tag
        candidates << [x, y]
      end
    end
    return false if candidates.empty?
    get_character(event_id).moveto(*candidates.sample)
    return true
  end
end
