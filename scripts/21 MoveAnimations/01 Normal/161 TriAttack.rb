ya = Yuki::Animation
# Tri Attack — three spheres form on the user, then strike the target as a ranged attack (no
# lunge). Two-phase frame animation: the first frames play anchored on the user, then the sprite
# jumps straight to the target's anchor (with a rescale) for the strike frames.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [5, 0.15], [6, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[7, 0.15], [8, 0.15], [9, 0.15], [10, 0.15], [11, 0.15], [10, 0.15], [11, 0.15], [12, 0.15],
                 [13, 0.15], [12, 0.15], [13, 0.15]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/tri_attack', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/tri_attack'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:tri_attack, :first_use, animation_user, animation_target)
