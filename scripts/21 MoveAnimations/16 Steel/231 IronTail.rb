ya = Yuki::Animation
# Iron Tail — a steel-hard tail slams into the target.
# The lunge is delayed to the audio peak (1.05s) rather than tied to the frames.
animation_user = ya.player(ya.wait(0.85), ya.user_lunge(0.35, 22, -11))

frame_waits = [[0, 0.5], [1, 0.075], [2, 0.075], [3, 0.075], [4, 0.085], [5, 0.085], [6, 0.085], [7, 0.085],
               [8, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/iron_tail', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/iron_tail'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:iron_tail, :first_use, animation_user, animation_target)
