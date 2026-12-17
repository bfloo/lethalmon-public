# Commande d'event du sable mouvant.
#
# Montage RMXP, un event par trou, posé sur la case CENTRALE :
#   - Graphisme : aucun (un event avec un graphisme bloquerait le passage, cf.
#     Game_Player#event_passable_check? qui ne laisse passer que les events sans charset) ;
#     cocher "Through" par sécurité.
#   - Trigger : Process Parallèle.
#   - Contenu de la page :
#
#       @> Conditional Branch: Script: quicksand(2)
#          @> Play SE: <son de chute>
#          @> Fadeout Screen
#          @> Transfer Player: [123: DJ27 Int -2], (010,008), <direction>, Fading: OFF
#          @> Fadein Screen
#          @> Branch End
#
# Le joueur est verrouillé du moment où il est avalé jusqu'au Transfer Player : inutile d'ajouter
# un Set Move Route ou un switch de blocage dans la branche.
#
# A NE PAS FAIRE : faire atterrir une chute à l'intérieur d'une autre zone de sable mouvant, le
# joueur serait réaspiré en boucle (la grâce d'entrée de Quicksand::ENTRY_GRACE ne protège que du
# déclenchement instantané pendant le fondu d'arrivée).
class Interpreter
  # Fait de l'event courant un sable mouvant et teste si le joueur vient d'être avalé.
  #
  # A utiliser dans une Conditional Branch > onglet Script, sur une page en Process Parallèle :
  #   quicksand(2)
  #
  # La zone est centrée sur l'event. La force en décide la taille et la forme :
  #   force 1 -> centre + les 4 cases adjacentes, sans les diagonales (5 cases)
  #   force 2 -> centre + les 8 cases adjacentes, diagonales comprises  (9 cases)
  #   force 3 -> losange de rayon 2 (13 cases)
  #   force 4 -> carré de rayon 2   (25 cases)
  #
  # @param force [Integer] force / taille du sable mouvant
  # @return [Boolean] true uniquement pendant que le joueur est avalé, false le reste du temps
  def quicksand(force = 2)
    return false unless (event = $game_map.events[@event_id])

    player = $game_player
    # Le joueur est déjà tenu : on ne répond true que si c'est bien NOTRE trou qui l'a avalé,
    # sinon deux sables mouvants sur la même map déclencheraient leurs deux branches.
    return player.quicksand_owner?(@event_id) && player.quicksand_swallowed? if player.in_quicksand?

    return false if player.quicksand_disabled?(@event_id)
    return false unless Quicksand.in_zone?(force, player.x - event.x, player.y - event.y)
    return false unless player.quicksand_startable?

    player.enter_in_quicksand_state(@event_id, event.x, event.y, force)
    return false
  end
end
