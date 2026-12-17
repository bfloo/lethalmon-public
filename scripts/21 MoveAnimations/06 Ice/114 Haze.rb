ya = Yuki::Animation
# Haze — field effect that resets all stat stages (8 frames, 540x191).
#
# The sheet is a full, opaque texture centered on the screen (set_position 160, 120), not anchored
# on a battler, so the zoom is absolute and opacity is lowered to keep the battle readable under
# it. The animation lives in animation_user only: the engine duplicates animation_target across
# every target, and a full-screen effect must never be duplicated.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.165], [1, 0.165], [2, 0.165], [3, 0.165], [4, 0.165], [5, 0.165], [6, 0.165], [7, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 540, 0, 540, 191), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/haze', :animation], [:set_rect, 0, 0, 540, 191], [:zoom=, 1.3], [:set_origin, 270, 95], [:set_position, 160, 120], [:opacity=, 170]),
  ya.resolved(
    ya.se_play('moves/haze'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:haze, :first_use, animation_user, animation_target)
