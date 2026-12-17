# Lowers the camera anchor while riding the DJ26 slope. The native camera keeps the player
# dead-center, which wastes the top half of the screen (nothing the player interacts with is ever
# above them during a slide) while giving barely any advance warning of what's coming up below.
#
# The shift itself eases in/out over DJ26_SLIDE_CAMERA_DURATION seconds instead of snapping,
# so entering/leaving the slope doesn't jolt the view.
class Game_Player
  # Screen Y the player is pinned to once fully into the slide, same subpixel unit as CENTER_Y
  # (128 per tile). Smaller than CENTER_Y: the player sits closer to the top of the screen, so
  # more of the map below them is visible. Tweak the ratio to taste.
  DJ26_SLIDE_CENTER_Y = (CENTER_Y * 0.5).round

  # Duration, in seconds, of the pan between the normal camera anchor and DJ26_SLIDE_CENTER_Y
  # (both ways: entering AND leaving the slope). 0 = old instant snap. Tweak freely.
  DJ26_SLIDE_CAMERA_DURATION = 1.0

  alias_method :dj26_slide_camera_default_update_scroll_map, :update_scroll_map
  alias_method :dj26_slide_camera_default_enter_state, :enter_in_dj26_slide_state
  alias_method :dj26_slide_camera_default_leave_state, :leave_dj26_slide_state

  # Starts (or lets continue) the ease-in towards DJ26_SLIDE_CENTER_Y.
  # @return [void]
  def enter_in_dj26_slide_state
    dj26_slide_camera_default_enter_state
    @dj26_slide_camera_anchor_y ||= CENTER_Y
  end

  # Starts (or lets continue) the ease-out back towards the normal CENTER_Y.
  # @return [void]
  def leave_dj26_slide_state
    dj26_slide_camera_default_leave_state
  end

  # Same as the native update_scroll_map while neither sliding nor mid-transition. While either
  # is true, the whole dead-zone/threshold scrolling is swapped for a direct pin of display_y to
  # (real_y - anchor), the anchor itself easing towards its target every frame -- that's what
  # turns the anchor change into a smooth pan instead of a jump: the native scroll_down/scroll_up
  # calls only ever preserve whatever on-screen gap already exists, they never close one on
  # their own, so they can't produce this pan by themselves.
  #
  # @param last_real_x [Integer] the last real_x value of the player
  # @param last_real_y [Integer] the last real_y value of the player
  def update_scroll_map(last_real_x, last_real_y)
    update_dj26_slide_camera_anchor
    return dj26_slide_camera_default_update_scroll_map(last_real_x, last_real_y) unless @dj26_slide_camera_anchor_y

    $game_map.scroll_left(last_real_x - @real_x) if @real_x < last_real_x && @real_x - $game_map.display_x < CENTER_X
    $game_map.scroll_right(@real_x - last_real_x) if @real_x > last_real_x && @real_x - $game_map.display_x > CENTER_X

    target_y = (@real_y - @dj26_slide_camera_anchor_y).round
    target_y = target_y.clamp(0, ($game_map.height - Game_Map::NUM_TILE_VIEW_Y) * 128) if $game_map.maplinker_disabled
    $game_map.display_y = target_y
  end

  # Advances @dj26_slide_camera_anchor_y towards its target (DJ26_SLIDE_CENTER_Y while sliding,
  # CENTER_Y otherwise) by one frame's worth of movement, and clears it once the anchor is back
  # to CENTER_Y and there's nothing left to override.
  # @return [void]
  def update_dj26_slide_camera_anchor
    return unless @dj26_slide_camera_anchor_y

    target = dj26_sliding? ? DJ26_SLIDE_CENTER_Y : CENTER_Y
    if DJ26_SLIDE_CAMERA_DURATION <= 0
      @dj26_slide_camera_anchor_y = target
    else
      step = (CENTER_Y - DJ26_SLIDE_CENTER_Y).abs / (DJ26_SLIDE_CAMERA_DURATION * Graphics.frame_rate)
      diff = target - @dj26_slide_camera_anchor_y
      @dj26_slide_camera_anchor_y += diff.abs <= step ? diff : step * (diff.positive? ? 1 : -1)
    end
    @dj26_slide_camera_anchor_y = nil if !dj26_sliding? && @dj26_slide_camera_anchor_y == CENTER_Y
  end
  private :update_dj26_slide_camera_anchor
end
