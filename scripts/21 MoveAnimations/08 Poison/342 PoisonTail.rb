ya = Yuki::Animation
# Poison Tail — venomous tail strike on the target, with the user's lunge.
animation_user = ya.user_lunge(0.35, 22, -11)

frame_waits = [[0, 0.065], [1, 0.065], [2, 0.065], [3, 0.075], [4, 0.075], [5, 0.075], [6, 0.075], [7, 0.075],
               [8, 0.075], [9, 0.075], [10, 0.075], [11, 0.075], [8, 0.075], [9, 0.075], [10, 0.075], [11, 0.075],
               [8, 0.075], [9, 0.075], [10, 0.075], [11, 0.075]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/poison_tail', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/poison_tail'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.4), ya.status_tone(1.4, :target, :poison)))

Battle::MoveAnimation.register_specific_animation(:poison_tail, :first_use, animation_user, animation_target)
