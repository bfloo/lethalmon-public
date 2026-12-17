# Réglages et géométrie du sable mouvant (style Relic Castle).
#
# Le joueur aspiré quitte la grille de tiles : sa position continue (@real_x/@real_y, 128 unités
# par case) est pilotée directement par Game_Player#update_quicksand_state. Toutes les vitesses de
# ce fichier sont donc exprimées en **unités real par frame**, la même unité que le moteur :
# Game_Character#update_real_position avance de 2**move_speed par frame, soit 8 en marche
# (move_speed 3) et 16 en course (move_speed 4).
#
# Tweak freely : rien ici n'est load-bearing, ce sont uniquement des réglages de ressenti.
module Quicksand
  module_function

  # Poussée du joueur quand il tient une direction dans le sable.
  # Très inférieure à la marche normale (8) : on pédale dans le sable, un déplacement latéral
  # coûte plus d'une seconde par case. La course ne donne aucun bonus, c'est un choix de design.
  # @return [Float]
  PLAYER_PUSH = 1.8

  # Attraction sur l'anneau extérieur de la zone.
  # Doit rester INFÉRIEURE à PLAYER_PUSH, sinon la zone devient inéchappable dès l'entrée.
  # @return [Float]
  PULL_AT_EDGE = 0.9

  # Attraction au contact du centre.
  # Doit rester SUPÉRIEURE à PLAYER_PUSH, sinon le trou n'avale jamais personne.
  # @return [Float]
  PULL_AT_CENTER = 2.6

  # Ce que donne le réglage ci-dessus, mesuré par simulation :
  #   - entrée sur une zone force 2 (rayon 1) sans rien faire      -> avalé en ~1,3 s
  #   - même entrée en luttant tout de suite vers l'extérieur      -> ressorti en ~1,2 s
  #   - entrée sur une zone force 4 (rayon 2) sans rien faire      -> avalé en ~2,6 s
  #   - point de non-retour (attraction > poussée)                 -> ~0,47 case du centre
  # Pour durcir : monter PULL_AT_EDGE (l'entrée devient risquée) ou PULL_AT_CENTER (le point de
  # non-retour s'éloigne du centre). Pour adoucir : monter PLAYER_PUSH.

  # Distance au centre (en unités real) en dessous de laquelle le joueur est avalé.
  # 16 = un huitième de case.
  # @return [Integer]
  ABSORB_DISTANCE = 16

  # Dépassement maximal (en unités real) autorisé vers une case bloquée.
  # Empêche le sprite de se retrouver à cheval sur un mur quand l'attraction le plaque dessus.
  # @return [Integer]
  WALL_MARGIN = 40

  # Frames d'immunité après un moveto du joueur (arrivée sur la map, téléportation).
  # Évite qu'une chute atterrissant près d'un autre trou ne soit aspirée avant le fondu d'arrivée.
  # @return [Integer]
  ENTRY_GRACE = 30

  # Filet de sécurité : nombre de frames d'immobilité TOTALE avant de relâcher le joueur.
  # Cas visé : un mur posé à l'intérieur de la zone, côté centre. Le joueur y est plaqué par
  # l'attraction et, si le mur est au-delà du point de non-retour, il ne peut plus ni ressortir
  # ni atteindre le centre. Le test porte sur une position strictement inchangée, donc un vrai
  # bras de fer (où les pas de 1 unité continuent de tomber) ne le déclenche jamais.
  # @return [Integer]
  STALL_TIMEOUT = 180

  # Filet de sécurité : nombre de frames pendant lesquelles le joueur reste verrouillé après
  # l'absorption en attendant que l'event fasse sa téléportation. Au-delà, on le relâche plutôt
  # que de soft-locker la partie (event mal monté, branche oubliée...).
  # @return [Integer]
  SWALLOW_TIMEOUT = 600

  # Masquer les followers pendant l'aspiration (ils ne suivent pas le hors-grille).
  # Même traitement que la chute dans un trou de PSDK (common event HOLE_FALLING).
  # @return [Boolean]
  HIDE_FOLLOWERS = true

  # Rayon en cases de la zone pour une force donnée.
  # @param force [Integer]
  # @return [Integer]
  def radius(force)
    return [(force + 1) / 2, 1].max
  end

  # Forme de la zone : une force impaire donne un losange (pas de diagonales), une force paire
  # donne un carré (diagonales comprises). La progression est donc :
  #   force 1 -> losange r1 : centre + 4 orthogonales  (5 cases)
  #   force 2 -> carré r1   : centre + 8               (9 cases)
  #   force 3 -> losange r2                            (13 cases)
  #   force 4 -> carré r2                              (25 cases)
  # @param force [Integer] force du sable mouvant
  # @param dx [Integer] écart en cases entre le joueur et le centre, sur x
  # @param dy [Integer] écart en cases entre le joueur et le centre, sur y
  # @return [Boolean] si la case fait partie de la zone d'aspiration
  def in_zone?(force, dx, dy)
    r = radius(force)
    return force.odd? ? (dx.abs + dy.abs <= r) : ([dx.abs, dy.abs].max <= r)
  end

  # Force d'attraction à une distance donnée du centre, interpolée linéairement entre
  # PULL_AT_EDGE et PULL_AT_CENTER.
  #
  # Le ratio est clampé à [0, 1] : les coins d'une zone carrée sont à radius * 128 * sqrt(2) du
  # centre, donc au-delà de la distance de référence, et doivent simplement rester à PULL_AT_EDGE.
  # @param distance [Float] distance au centre en unités real
  # @param force [Integer] force du sable mouvant
  # @return [Float]
  def pull_strength(distance, force)
    ratio = (distance / (radius(force) * 128.0)).clamp(0.0, 1.0)
    return PULL_AT_CENTER + (PULL_AT_EDGE - PULL_AT_CENTER) * ratio
  end
end
