class Interpreter
  # Update per-frame de tous les roamings de la map courante.
  # À appeler depuis un Parallel Process.
  #
  # @return [void]
  def update_roaming_pokemon
    entries = RoamingPokemon.update_all
    trigger_pending_roaming_battles(entries)
  end

  # Lance le combat pour la 1re entrée avec needs_battle.
  # Appelé depuis le contexte Interpreter pour que @wait_count fonctionne.
  #
  # Attend aussi que l'interpréteur principal soit libre (event en cours ou sur
  # le point de démarrer) : le parallel tourne dans $game_map.update, AVANT
  # map_interpreter.update de la même frame. Lancer le combat là laissait l'event
  # (ex. ramassage d'objet) afficher son message via $scene.display_message sur
  # un Battle::Scene pas encore main_begin → Visual#update sur @weather nil.
  # needs_battle reste latché et le combat part dès que l'event est fini.
  #
  # @param entries [Array<Hash>]
  # @return [void]
  def trigger_pending_roaming_battles(entries)
    return if $game_temp.message_window_showing || $game_temp.message_text
    return if $game_system.map_interpreter.running?
    return if $game_map.events.each_value.any?(&:starting)

    entry = RoamingPokemon.find_pending_battle(entries)
    return unless entry

    RoamingPokemon.trigger_battle(entry)
    @wait_count = 2
  end

  # Interaction joueur (Script Call sur trigger Action Button).
  # Pose juste le flag needs_battle ; le parallel process lance le combat
  # la même frame. Source unique d'init combat → pas de race possible
  # avec un double Battle::Scene leakée. Cf. README.md.
  #
  # @param key [Symbol] clé META de l'entrée
  # @return [void]
  def interact_roaming_pokemon(key)
    entry = RoamingPokemon.find_interactable_entry(key)
    return unless entry

    entry[:needs_battle] = true
    @wait_count = 2
  end
end
