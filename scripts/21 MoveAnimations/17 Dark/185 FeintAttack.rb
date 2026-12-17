ya = Yuki::Animation
# Feint Attack — an innocent approach (frame 0 holds 0.7s) followed by a sudden strike, the
# lunge delayed to land with the hit.
animation_user = ya.player(ya.wait(0.65), ya.user_lunge(0.35, 22, -11))

frame_waits = [[0, 0.7], [1, 0.085], [2, 0.1], [3, 0.1], [4, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/feint_attack', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/feint_attack'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:feint_attack, :first_use, animation_user, animation_target)
