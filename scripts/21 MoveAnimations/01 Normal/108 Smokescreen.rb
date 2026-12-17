ya = Yuki::Animation
# Smokescreen — full-screen smoke effect that lowers the field's accuracy.
#
# The sheet is a full, opaque texture with no transparent pixels, so it is centered on the
# screen rather than anchored on a battler, and its zoom is an absolute value rather than a
# particle scale. Opacity is reduced so the battle stays readable underneath. Runs on the user
# side: the engine duplicates target-side animations per target, and a full-screen effect must
# never be duplicated.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.165], [1, 0.165], [2, 0.165], [3, 0.165], [4, 0.165], [5, 0.165], [6, 0.165], [7, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 540, 0, 540, 191), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/smokescreen', :animation], [:set_rect, 0, 0, 540, 191], [:zoom=, 1.3], [:set_origin, 270, 95], [:set_position, 160, 120], [:opacity=, 170]),
  ya.resolved(
    ya.se_play('moves/smokescreen'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:smokescreen, :first_use, animation_user, animation_target)
