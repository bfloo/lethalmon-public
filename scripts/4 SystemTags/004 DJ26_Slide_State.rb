# Adds the DJ26_Slide SystemTag to the native "sliding" system (the one used by Ice/Rapids)
# so stepping onto it automatically starts the slide and stepping off automatically stops it.
# Unlike Ice/Rapids, the player keeps control of the left/right movement while sliding down.
#
# Both tables are shared by every character, so the movement mapping is registered too: an event
# that walks onto the tag would otherwise enter the sliding state with no movement attached to it,
# and Game_Character#update bails on @sliding, freezing it for good. The player never reads that
# mapping (Game_Player#update_sliding below takes over for this tag).
class Game_Character
  SlideTags << GameData::SystemTags::DJ26_Slide
  SLIDE_TAG_TO_MOVEMENT[GameData::SystemTags::DJ26_Slide] = :move_down
end

class Game_Player
  STATE_MOVEMENT_INFO[:dj26_slide] = [5, 4] # move_speed 5, same move_frequency as other states

  alias_method :dj26_slide_default_update_sliding, :update_sliding
  alias_method :dj26_slide_default_stop_slide, :stop_slide
  alias_method :dj26_slide_default_update_stop, :update_stop
  alias_method :dj26_slide_default_update_pattern, :update_pattern
  alias_method :dj26_slide_default_moveto, :moveto

  # Handles being teleported mid-slide. By the time this runs the destination map is already set
  # up, so its system tag tells the two cases apart:
  #
  # - Landing back on a slide tile is the slope loop (bottom of the slope warped back to the top).
  #   A same-map warp keeps the particle stack alive but leaves every mark at its old coordinates,
  #   so the trail is shifted by the same delta to follow the player — otherwise it would vanish
  #   at the exact moment of the jump and give the loop away. Shifting happens before the move so
  #   the particle the teleport itself pushes (moveto ends up in particle_push) stays put on the
  #   arrival tile.
  # - Landing anywhere else means leaving the slope, and the state has to go NOW rather than on the
  #   next frame: transfer_player_begin applies the warp's direction right after this call and
  #   skips it while direction_fix is still on, which would strand the player facing down.
  def moveto(x, y)
    if @state == :dj26_slide
      if $game_map.system_tag(x, y) == GameData::SystemTags::DJ26_Slide
        Yuki::Particles.shift_all(x - @x, y - @y)
      else
        stop_slide
      end
    end
    dj26_slide_default_moveto(x, y)
  end

  # Custom sliding update for DJ26_Slide: forces a downward movement each step but lets the
  # player steer left/right, unlike the native Ice/Rapids sliding which always uses a fixed direction.
  #
  # Steering uses the diagonal moves (the ones the stairs rely on) so the lateral input never
  # cancels the descent: one step moves down AND sideways. Fallbacks, in order: straight down
  # when the diagonal is blocked, then purely lateral when the way down is blocked too.
  def update_sliding
    return dj26_slide_default_update_sliding unless @sliding_parameter == GameData::SystemTags::DJ26_Slide

    return stop_slide unless can_slide?

    enter_in_dj26_slide_state unless @state == :dj26_slide
    # Native player movement checks message_window_showing before starting a new step (see
    # Game_Player#update); this custom sliding loop bypasses that entirely, so a message popping
    # up mid-slide (e.g. from a slot's Player Touch) never paused it. Gated here rather than in
    # can_slide? so an in-progress tile move still finishes (update_move keeps running below)
    # instead of snapping the player mid-tile.
    unless moving? || $game_temp.message_window_showing
      case Input.dir4
      when 4 then dj26_slide_steer(:move_lower_left, :move_left, -1)
      when 6 then dj26_slide_steer(:move_lower_right, :move_right, 1)
      else dj26_slide_try_move(:move_down, @x, @y + 1)
      end
    end
    update_move
  end

  # One steering step: a diagonal move goes down AND sideways, so the lateral input never
  # cancels the descent. Diagonal moves have no bump side effect (blocked, they simply do
  # nothing), hence no @sliding to restore and no touch check to relay here — we just fall
  # back to straight down, then to purely lateral when the way down is blocked too.
  #
  # @param diagonal [Symbol] diagonal move to attempt first
  # @param lateral [Symbol] last resort move, when down is blocked as well
  # @param x_offset [Integer] x delta of the lateral move, to locate what blocks it
  # @return [void]
  def dj26_slide_steer(diagonal, lateral, x_offset)
    send(diagonal)
    return if moving?

    dj26_slide_try_move(:move_down, @x, @y + 1) || dj26_slide_try_move(lateral, @x + x_offset, @y)
  end

  # Attempts a slide movement in the given direction.
  # - If it succeeds, we're done (returns true).
  # - If it's blocked by a wall/StopSlide tile, the native code already cleared @sliding: we let
  #   it be (returns false) so the caller can fallback (e.g. left/right bumping a wall falls back
  #   to move_down) or, if there's no fallback, the slide ends naturally (see update_stop).
  # - If it's blocked by a live event (e.g. a fixed encounter with the "Event Touch" trigger), the
  #   move still fires the event's touch check, but we restore @sliding so the slide keeps
  #   retrying every frame and resumes on its own once the event clears the tile (no extra
  #   input needed).
  # @return [Boolean] true if moved or being retried against an event, false if genuinely blocked
  def dj26_slide_try_move(method_name, target_x, target_y)
    send(method_name)
    return true if moving?
    return false if event_passable_check?(target_x, target_y, @z, $game_map)

    @sliding = true
    true
  end

  def stop_slide
    leave_dj26_slide_state if @state == :dj26_slide
    dj26_slide_default_stop_slide
  end

  # Safety net: if the player got bumped out of the slide (wall right below/beside), the native
  # engine clears @sliding directly without going through stop_slide, so we restore the normal
  # state here to avoid staying stuck with the sliding graphic and parameters.
  def update_stop
    leave_dj26_slide_state if @state == :dj26_slide && !@sliding
    dj26_slide_default_update_stop
  end

  # The native update_pattern freezes the walk animation whenever @sliding is true (fine for
  # Ice which has no dedicated graphic, but it kept player-m-sliding stuck on a single frame).
  # Hiding the flag from it, rather than reimplementing it, keeps the rest of the walk cycle
  # (charset animations, step_anime) in sync with the engine.
  def update_pattern
    return dj26_slide_default_update_pattern unless @state == :dj26_slide

    was_sliding = @sliding
    @sliding = false
    dj26_slide_default_update_pattern
    @sliding = was_sliding
  end

  private :update_sliding, :dj26_slide_steer, :dj26_slide_try_move,
          :stop_slide, :update_stop, :update_pattern

  # Enter the DJ26 slide state: dedicated graphic, speed 5, direction locked facing down.
  def enter_in_dj26_slide_state
    @state = :dj26_slide
    @direction_fix = true
    @direction = 2
    $game_switches[::Yuki::Sw::EV_Run] = false if $game_switches
    update_move_parameter(:dj26_slide)
    set_appearance(dj26_slide_charset)
    @pattern = 0
    update_pattern_state
  end

  # Slide graphic matching the suit the player wears (charset_base: player/yellow/green/blue, see
  # Interpreter#change_suit). Falls back to the default suit if that suit has no slide graphic.
  # @return [String]
  def dj26_slide_charset
    charset = "#{@charset_base}-m-sliding"
    return RPG::Cache.character_exist?(charset) ? charset : 'player-m-sliding'
  end

  # Leave the DJ26 slide state and go back to the previous appearance/state.
  def leave_dj26_slide_state
    @direction_fix = false
    return_to_previous_state
  end

  # @return [Boolean] whether the player is currently riding the DJ26 slope.
  def dj26_sliding?
    return @state == :dj26_slide
  end
end

# Lets the player open the menu while riding the DJ26 slope. Native Scene_Map#update_scene_calling
# excludes $game_player.sliding? from the menu trigger outright, which makes sense for the native
# Ice/Rapids push (a short forced sequence) but not for DJ26_Slide, a piloted descent the player is
# meant to be able to pause. sliding? itself can't be touched here: the movement engine (passability,
# follower sync...) still needs it true for the whole descent.
#
# The body duplicates the native method rather than composing with it: update_scene_calling has no
# hook point to extend, only the menu-trigger condition inside it needs to change.
class Scene_Map
  alias_method :dj26_slide_default_update_scene_calling, :update_scene_calling

  # Drops the moving? gate entirely for DJ26_Slide. During the continuous slide, Game_Player's
  # own update (called earlier in the same frame, before this method) restarts the next step and
  # flips moving? back to true as soon as the previous one finishes — so from here moving? is
  # essentially never seen false, and Input.trigger?(:X), true for a single frame, gets lost
  # almost every time it doesn't land on that razor-thin window. Opening the menu mid-tile-
  # animation is harmless (Graphics.freeze pauses everything; real_x/real_y just resume once back).
  def update_scene_calling
    return dj26_slide_default_update_scene_calling unless $game_player.dj26_sliding?
    # Map remplacée pendant ce frame (fin d'un combat lancé par call_scene) : 0 Temporaire 178
    return if replaced_by_another_scene?

    if player_menu_trigger && !($game_system.map_interpreter.running? || $game_system.menu_disabled)
      $game_temp.menu_calling = true
      $game_temp.menu_beep = true
    end
    call_menu if $game_temp.menu_calling
  end
  private :update_scene_calling
end
