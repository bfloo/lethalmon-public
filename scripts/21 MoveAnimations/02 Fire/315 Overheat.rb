ya = Yuki::Animation
# Overheat — the user burns up and settles back into smoke, with a screen shake (9 frames of
# 104x192).
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.3], [1, 0.3], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.1], [6, 0.2], [7, 0.2],
               [8, 0.2]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/overheat', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1.75, 1.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/overheat'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# The screen shake belongs on the user side: the target-side animation is duplicated once per
# target in double battles.
animation_user = ya.parallel(
  main_animation,
  ya.player(ya.wait(0.7), ya.battle_screen_shake(6, 0.08, 3))
)

Battle::MoveAnimation.register_specific_animation(:overheat, :first_use, animation_user, animation_target)
