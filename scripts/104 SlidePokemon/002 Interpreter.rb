class Interpreter
  # Update per-frame des Pokémon de la zone de glissade.
  # À appeler depuis un Parallel Process.
  #
  # @return [void]
  def update_slide_pokemon
    SlidePokemon.update_all
    trigger_pending_slide_battle
  end

  # Lance le combat du slot en attente. Appelé depuis le contexte Interpreter
  # pour que @wait_count fonctionne, et depuis le parallel process uniquement
  # (source unique d'init combat).
  #
  # @return [void]
  def trigger_pending_slide_battle
    slot = SlidePokemon.find_pending_battle
    return unless slot

    SlidePokemon.trigger_battle(slot)
    @wait_count = 2
  end

  # Retire les Pokémon et pokéballs en place et en refait apparaître aussitôt, en repartant de
  # la position courante du joueur, puis facture le tour de pente. À appeler APRÈS le Transfer
  # Player quand on reboucle le joueur du bas de la pente vers le haut.
  #
  # @param steps [Integer, nil] pas de donjon facturés pour ce tour (nil = valeur de la zone)
  # @return [void]
  def reset_existing_pokemon(steps = nil)
    SlidePokemon.reset_existing_pokemon(steps)
  end

  # Contact joueur (Script Call de l'event slot, trigger Event Touch).
  # Pose juste le flag ; le parallel process lance le combat la même frame.
  #
  # @return [void]
  def interact_slide_pokemon
    SlidePokemon.mark_needs_battle(@event_id)
    @wait_count = 2
  end

  # Ramassage de la pokéball au sol (Script Call de l'event slot, trigger Player Touch).
  # Ne sert qu'aux ramassages faits en marchant : pendant une glissade, PSDK n'évalue pas les
  # triggers de contact, et c'est le parallel process qui détecte le survol.
  #
  # @return [void]
  def pickup_slide_ball
    SlidePokemon.collect_event(@event_id)
  end

  # Affiche le bandeau de tuto « <- Se déplacer lors de la glissade -> » (Script Call, en général
  # au premier passage dans une zone de glissade). Bandeau non bloquant, comme les ramassages.
  #
  # @return [void]
  def show_slide_move_tutorial
    SlidePokemon.show_slide_move_tutorial
  end
end
