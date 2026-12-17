ya = Yuki::Animation
# Heavy Slam — the user throws its full weight into the target, with a lunge and a crush.
animation_user = ya.user_lunge(0.35, 22, -11)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
# The target is crushed under the user's weight (a > 0 widens, b < 0 flattens).
parallel_to_frames = ya.player(ya.wait(0.1), ya.compress(0.25, :target, 0.18, -0.35))

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/heavy_slam', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/heavy_slam'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.12, tone: [0.75, 0.85, 1]))

Battle::MoveAnimation.register_specific_animation(:heavy_slam, :first_use, animation_user, animation_target)
