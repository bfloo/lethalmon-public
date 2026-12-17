ya = Yuki::Animation
# Dragon Tail — a tail sweep that knocks the target back, with the user lunging forward.
animation_user = ya.player(ya.wait(0.325), ya.user_lunge(0.35, 22, -11))

frame_waits = [[0, 0.065], [1, 0.065], [2, 0.065], [3, 0.075], [4, 0.075], [5, 0.075], [6, 0.075], [7, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/dragon_tail', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/dragon_tail'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:dragon_tail, :first_use, animation_user, animation_target)
