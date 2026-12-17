class Interpreter
  class << self
    attr_accessor :player_did_step
  end

  # Renvoie true une seule fois, juste après que le joueur ait terminé un pas
  # (le flag est consommé : il refaudra attendre le pas suivant pour que ça
  # redevienne true).
  # A utiliser dans une Conditional Branch > onglet Script :
  #   player_just_stepped?
  def player_just_stepped?
    result = Interpreter.player_did_step
    Interpreter.player_did_step = false
    return result
  end
end

Scheduler::EventTasks.on(:end_step, 'Player step flag (0 Temporaire)', -1) { Interpreter.player_did_step = true }

# Un pas ne doit pas "survivre" à une interruption (combat, menu, ...).
# Sans ça, un pas effectué APRES un spawn mais AVANT que le flag ne soit
# reconsommé (ex: le joueur marche vers l'event à déclencher, ou bouge pendant
# un Wait) reste en attente pendant tout le combat, puis est lu au retour sur
# la map comme un "nouveau pas" => déclenchement fantôme.
# On repart donc propre à la fin de chaque scène.
Scheduler.add_proc(:on_scene_switch, :any, 'Reset player step flag', 100) do
  Interpreter.player_did_step = false
end
