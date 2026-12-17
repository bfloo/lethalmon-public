ya = Yuki::Animation
# Dizzy Punch — an uppercut that makes the target see birds, with a lunge from the user.
animation_user = ya.player(ya.wait(0.2), ya.user_lunge(0.35, 22, -11))

frame_waits = [[0, 0.15], [1, 0.15], [2, 0.18], [3, 0.18], [4, 0.18], [0, 0.15], [1, 0.15], [2, 0.18],
               [3, 0.18], [4, 0.18]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/dizzy_punch', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/dizzy_punch'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Confusion status tone, timed to when the birds appear.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.3), ya.status_tone(0.8, :target, :confusion)))

Battle::MoveAnimation.register_specific_animation(:dizzy_punch, :first_use, animation_user, animation_target)
