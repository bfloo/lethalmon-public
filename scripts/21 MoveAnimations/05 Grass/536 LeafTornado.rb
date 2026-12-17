ya = Yuki::Animation
# Leaf Tornado — ranged move: the whirlwind forms on the user, then jumps to the target.
# The same sprite is reused across both phases: it plays its frames anchored on the user, then is
# re-anchored on the target and re-zoomed for the second half of the frames.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [0, 0.1], [1, 0.1], [2, 0.1],
                 [3, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[3, 0.1], [0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/leaf_tornado', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1, 1),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/leaf_tornado'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:leaf_tornado, :first_use, animation_user, animation_target)
