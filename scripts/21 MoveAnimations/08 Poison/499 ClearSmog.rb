ya = Yuki::Animation
# Clear Smog — a dark haze clearing every stat change on the field.
#
# This is a field effect: the sheet is centered on the screen (set_position 160, 120) rather than
# on a battler, so the zoom is an absolute value instead of a scale relative to an anchor, and
# opacity is reduced to keep the battle readable underneath. The animation lives on the user side
# only, since the engine duplicates the target animation and a full-screen effect must never play
# twice.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.165], [1, 0.165], [2, 0.165], [3, 0.165], [4, 0.165], [5, 0.165], [6, 0.165], [7, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 540, 0, 540, 191), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/clear_smog', :animation], [:set_rect, 0, 0, 540, 191], [:zoom=, 1.3], [:set_origin, 270, 95], [:set_position, 160, 120], [:opacity=, 170]),
  ya.resolved(
    ya.se_play('moves/clear_smog'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:clear_smog, :first_use, animation_user, animation_target)
