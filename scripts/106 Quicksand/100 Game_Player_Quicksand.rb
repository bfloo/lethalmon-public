# État "sable mouvant" du joueur : une aspiration continue vers le centre d'un trou, dont on peut
# se dégager en luttant à contresens, et qui avale le joueur s'il atteint le centre.
#
# Contrairement à tout le reste du moteur, le joueur quitte ici la grille de tiles : sa position
# continue @real_x/@real_y (128 unités par case) est pilotée directement, tandis que @x/@y ne sert
# plus qu'à la logique (passabilité, z, sortie de zone) et ne bascule qu'au passage de la demi-case.
#
# Le squelette est celui de l'état :sinking du marais profond
# (pokemonsdk/.../460 Game_Player_state.rb#update_enter_sinking_state) : on prend la main sur la
# frame entière via @update_callback — Game_Player#update commence par
# `return send(@update_callback) if @update_callback`, ce qui coupe aussi la lecture des inputs
# natifs — puis on appelle update_scroll_map(last_real_x, last_real_y) NOUS-MÊME. C'est
# indispensable : update_scroll_map compare @real_x à sa valeur lue au début de la même frame,
# donc une écriture faite depuis l'extérieur de Game_Player#update donnerait un delta nul et la
# caméra resterait figée pendant que le sprite dérive.
class Game_Player
  alias_method :quicksand_default_moveto, :moveto

  # Le Transfer Player de l'event de sable passe forcément par ici : on nettoie l'état avant que
  # le moteur ne réinstalle le joueur (moveto enchaîne sur moveto_system_tag_manage et les
  # particules, qui n'ont rien à faire avec une position hors grille).
  #
  # On en profite pour armer la grâce d'entrée : à l'arrivée sur une map, le joueur ne doit pas
  # être aspiré avant la fin du fondu si le point de chute est proche d'un autre trou.
  def moveto(x, y)
    quicksand_release_resources if @quicksand
    @quicksand_grace_until = Graphics.frame_count + Quicksand::ENTRY_GRACE
    @quicksand_disabled = nil
    quicksand_default_moveto(x, y)
  end

  # Le joueur est-il actuellement dans une zone de sable mouvant ?
  # @return [Boolean]
  def in_quicksand?
    return !@quicksand.nil?
  end

  # Le sable qui tient le joueur est-il celui de cet event ?
  # @param event_id [Integer] id de l'event de sable qui pose la question
  # @return [Boolean]
  def quicksand_owner?(event_id)
    return false unless @quicksand

    return @quicksand[:event_id] == event_id && @quicksand[:map_id] == $game_map.map_id
  end

  # Le joueur vient-il d'être avalé ? Reste vrai tant que l'event n'a pas téléporté le joueur,
  # ce qui laisse à sa séquence (SE, fondu, Transfer Player) le temps de se dérouler.
  # @return [Boolean]
  def quicksand_swallowed?
    return @quicksand_phase == :swallowed
  end

  # Ce trou a-t-il été neutralisé par un filet de sécurité ? Vrai uniquement après un incident
  # signalé dans les logs (event qui n'a jamais téléporté le joueur), et jusqu'à sa prochaine
  # téléportation. Sert à ne pas boucler sur un event mal monté.
  # @param event_id [Integer] id de l'event de sable qui pose la question
  # @return [Boolean]
  def quicksand_disabled?(event_id)
    return @quicksand_disabled&.include?([$game_map.map_id, event_id]) || false
  end

  # Le joueur peut-il se faire attraper maintenant ? On refuse dans tous les cas où il est déjà
  # occupé par autre chose : le sable ne doit jamais voler la main à une cinématique, un combat
  # qui démarre, un surf ou une move route forcée.
  #
  # Le refus sur moving?/jumping? est le plus important : PSDK pose @x/@y sur la case d'arrivée
  # DÈS le début d'un pas, alors que @real_x/@real_y mettent encore une quinzaine de frames à la
  # rejoindre. Attraper le joueur à cet instant le placerait à près d'une case de sa propre
  # tuile, ce qui casse l'invariant de quicksand_drift_axis (|@real_* - @x * 128| <= 64) : dès la
  # première frame de dérive, la case rebasculerait sur celle d'où le joueur vient — hors zone —
  # et il serait recraché aussitôt. On attend donc qu'il soit posé sur sa case.
  # @return [Boolean]
  def quicksand_startable?
    return false if moving? || jumping?
    return false if @update_callback || @move_route_forcing || @sliding || @surfing
    return false if $game_temp.player_transferring || $game_temp.message_window_showing
    return false if $game_system.map_interpreter.running?
    return false if @quicksand_grace_until && Graphics.frame_count < @quicksand_grace_until

    return true
  end

  # Fait entrer le joueur dans le sable mouvant.
  # @param event_id [Integer] id de l'event qui porte le sable (pour que deux trous sur la même
  #   map ne se volent pas le joueur)
  # @param center_x [Integer] x de la case centrale du trou
  # @param center_y [Integer] y de la case centrale du trou
  # @param force [Integer] force du sable mouvant (cf. Quicksand.in_zone?)
  # @return [void]
  def enter_in_quicksand_state(event_id, center_x, center_y, force)
    @quicksand = { event_id: event_id, map_id: $game_map.map_id, x: center_x, y: center_y, force: force }
    @quicksand_phase = :drifting
    @quicksand_count = 0
    # Accumulateurs de la partie fractionnaire du déplacement : @real_x/@real_y doivent rester
    # entiers (ils alimentent screen_x/screen_y puis display_x/display_y, que le tilemap attend
    # en entier), alors que les vitesses du sable sont des flottants de l'ordre de quelques
    # unités par frame.
    @quicksand_frac_x = 0.0
    @quicksand_frac_y = 0.0
    @quicksand_stall_x = nil
    @quicksand_stall_y = nil
    @quicksand_stall_count = 0
    # Ceinture et bretelles : quicksand_startable? garantit déjà que le joueur est posé sur sa
    # case, on rend l'invariant explicite pour que la dérive parte toujours d'un état propre.
    @real_x = @x * 128
    @real_y = @y * 128
    if Quicksand::HIDE_FOLLOWERS && $game_switches[Yuki::Sw::FM_Enabled]
      @quicksand_followers_hidden = true
      Yuki::FollowMe.smart_disable
    end
    enter_in_walking_state
    @update_callback = :update_quicksand_state
  end

  private

  # Une frame d'aspiration.
  def update_quicksand_state
    last_real_x = @real_x
    last_real_y = @real_y

    # Une cinématique ou un message qui démarre pendant l'aspiration gèle la physique : le joueur
    # reste tenu (le callback garde la main) mais ne dérive plus pendant le dialogue.
    unless $game_temp.message_window_showing || $game_system.map_interpreter.running?
      return if quicksand_apply_drift == :swallowed
      return if quicksand_check_stall

      @stop_count = 0 # sinon update_pattern rabat le sprite sur son pattern d'arrêt
      @anime_count += 1.5
      update_pattern
    end

    update_scroll_map(last_real_x, last_real_y)
    quicksand_check_escape
  end

  # Calcule et applique le déplacement de la frame.
  # @return [Symbol, nil] :swallowed quand le joueur vient d'atteindre le centre
  def quicksand_apply_drift
    dx = @quicksand[:x] * 128 - @real_x
    dy = @quicksand[:y] * 128 - @real_y
    distance = Math.sqrt(dx * dx + dy * dy)
    return quicksand_swallow if distance < Quicksand::ABSORB_DISTANCE

    pull = Quicksand.pull_strength(distance, @quicksand[:force])
    vx = dx / distance * pull
    vy = dy / distance * pull

    dir = Input.dir4
    case dir
    when 2 then vy += Quicksand::PLAYER_PUSH
    when 4 then vx -= Quicksand::PLAYER_PUSH
    when 6 then vx += Quicksand::PLAYER_PUSH
    when 8 then vy -= Quicksand::PLAYER_PUSH
    end
    # Le joueur regarde là où il lutte, et à défaut là où le sable l'emmène.
    quicksand_face(dir.zero? ? (dx.abs > dy.abs ? (dx > 0 ? 6 : 4) : (dy > 0 ? 2 : 8)) : dir)

    # x puis y, chacun avec son propre test de passabilité : c'est ce qui donne gratuitement le
    # glissement le long des murs (l'axe bloqué est clampé, l'autre continue).
    quicksand_drift_axis(:x, vx)
    quicksand_drift_axis(:y, vy)
    return nil
  end

  # Applique le déplacement d'un axe, en gérant la bascule de case et les murs.
  # @param axis [Symbol] :x ou :y
  # @param velocity [Float] vitesse en unités real par frame
  # @return [void]
  def quicksand_drift_axis(axis, velocity)
    on_x = axis == :x
    # Accumulation de la partie fractionnaire : to_i tronque vers zéro et le reste garde son
    # signe, donc le cumul reste exact dans les deux sens.
    frac = (on_x ? @quicksand_frac_x : @quicksand_frac_y) + velocity
    step = frac.to_i
    frac -= step
    on_x ? (@quicksand_frac_x = frac) : (@quicksand_frac_y = frac)
    return if step.zero?

    tile = on_x ? @x : @y
    new_real = (on_x ? @real_x : @real_y) + step
    offset = new_real - tile * 128

    # Dès que le joueur déborde de WALL_MARGIN vers la case voisine, on teste si elle est
    # franchissable. Le test est volontairement fait AVANT la demi-case : sans ça, un joueur
    # plaqué contre un mur oscillerait entre le clamp et la demi-case à chaque frame.
    if offset.abs > Quicksand::WALL_MARGIN
      direction = on_x ? (offset > 0 ? 6 : 4) : (offset > 0 ? 2 : 8)
      if passable?(@x, @y, direction)
        # La case ne bascule qu'au franchissement de la demi-case, comme le fait le moteur.
        if offset.abs > 64
          new_tile = tile + (offset > 0 ? 1 : -1)
          on_x ? (@x = new_tile) : (@y = new_tile)
        end
      else
        limit = tile * 128 + (offset > 0 ? Quicksand::WALL_MARGIN : -Quicksand::WALL_MARGIN)
        new_real = offset > 0 ? [new_real, limit].min : [new_real, limit].max
        # On purge l'accumulateur : inutile de continuer à pousser contre un mur.
        on_x ? (@quicksand_frac_x = 0.0) : (@quicksand_frac_y = 0.0)
      end
    end

    on_x ? (@real_x = new_real) : (@real_y = new_real)
  end

  # Détecte un blocage définitif et déclenche l'absorption plutôt que de laisser le joueur coincé.
  #
  # Le cas réel : un mur posé DANS la zone, entre le joueur et le centre, au-delà du point de
  # non-retour. L'attraction le plaque contre le mur (l'axe est clampé, l'axe perpendiculaire n'a
  # plus de composante), il ne peut donc ni ressortir ni être avalé — et comme moving? reste vrai
  # pendant l'aspiration, le menu est fermé : la partie serait bel et bien bloquée.
  #
  # On l'avale plutôt que de le relâcher : un relâchement le reposerait au milieu de la zone, où
  # le process parallèle le rattraperait à la frame suivante, en boucle. L'absorption, elle, se
  # termine toujours — c'est l'event qui téléporte le joueur hors de la zone.
  #
  # Le test exige une position strictement inchangée, ce qu'un bras de fer normal ne produit
  # jamais (les vitesses flottantes font tomber un pas de temps en temps).
  # @return [Boolean] true si le joueur vient d'être avalé de force
  def quicksand_check_stall
    if @real_x == @quicksand_stall_x && @real_y == @quicksand_stall_y
      @quicksand_stall_count += 1
      return false if @quicksand_stall_count < Quicksand::STALL_TIMEOUT

      log_error("Quicksand: joueur immobilisé en (#{@x}, #{@y}) par l'event #{@quicksand[:event_id]} " \
                '— un obstacle bloque la zone entre le joueur et le centre, absorption forcée.')
      quicksand_swallow
      return true
    end

    @quicksand_stall_x = @real_x
    @quicksand_stall_y = @real_y
    @quicksand_stall_count = 0
    return false
  end

  # Oriente le joueur sans casser un éventuel direction_fix.
  # @param direction [Integer] 2, 4, 6 ou 8
  # @return [void]
  def quicksand_face(direction)
    return if @direction_fix

    @direction = direction
  end

  # Le joueur a regagné une case hors de la zone : on le relâche.
  # @return [void]
  def quicksand_check_escape
    return unless @quicksand
    return if @quicksand_phase == :swallowed
    return if Quicksand.in_zone?(@quicksand[:force], @x - @quicksand[:x], @y - @quicksand[:y])

    @update_callback = :update_quicksand_release
  end

  # Le joueur a atteint le centre : on le verrouille et on laisse l'event jouer sa séquence de
  # chute (c'est lui qui décide du son, du fondu et de la destination).
  # @return [Symbol] :swallowed
  def quicksand_swallow
    @quicksand_phase = :swallowed
    @quicksand_count = 0
    @update_callback = :update_quicksand_swallowed
    return :swallowed
  end

  # Verrouillage pendant la séquence de l'event, avec filet de sécurité : si l'event ne téléporte
  # jamais le joueur (branche oubliée, condition mal montée), on le relâche plutôt que de laisser
  # la partie soft-lockée.
  #
  # On neutralise alors ce trou jusqu'à la prochaine téléportation du joueur : le relâchement le
  # repose au centre de la zone, où le process parallèle le rattraperait immédiatement, en boucle.
  def update_quicksand_swallowed
    @quicksand_count += 1
    return if @quicksand_count < Quicksand::SWALLOW_TIMEOUT

    log_error("Quicksand: l'event #{@quicksand[:event_id]} n'a pas téléporté le joueur après " \
              "#{Quicksand::SWALLOW_TIMEOUT} frames — vérifier la branche conditionnelle de " \
              'la page. Relâchement de sécurité et trou neutralisé.')
    (@quicksand_disabled ||= []) << [@quicksand[:map_id], @quicksand[:event_id]]
    @quicksand_phase = :drifting
    @update_callback = :update_quicksand_release
  end

  # Recalage en douceur sur le centre de la case avant de rendre la main : tant que @real_* n'est
  # pas revenu sur @x/@y * 128, moving? est vrai et update_move fait le rattrapage à la vitesse
  # normale du joueur. Repris tel quel de update_enter_sinking_state.
  def update_quicksand_release
    if moving?
      last_real_x = @real_x
      last_real_y = @real_y
      update_move
      update_scroll_map(last_real_x, last_real_y)
      return update_pattern
    end

    quicksand_release_resources
    return_to_previous_state
  end

  # Remise à zéro de l'état, sans toucher à la position : appelé aussi bien par la sortie normale
  # que par moveto (téléportation de l'event).
  # @return [void]
  def quicksand_release_resources
    @quicksand = nil
    @quicksand_phase = nil
    @quicksand_count = 0
    @quicksand_frac_x = 0.0
    @quicksand_frac_y = 0.0
    @update_callback = nil
    return unless @quicksand_followers_hidden

    @quicksand_followers_hidden = false
    Yuki::FollowMe.smart_enable
  end
end
