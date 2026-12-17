ya = Yuki::Animation
# Charge — the user builds up electricity for later use (9 frames, 104x192).
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.15], [1, 0.15], [2, 0.15], [0, 0.15], [1, 0.15], [2, 0.15], [0, 0.15], [1, 0.15],
               [2, 0.15], [0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [5, 0.15], [6, 0.15],
               [5, 0.15], [6, 0.15], [7, 0.15], [8, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/charge', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/charge'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:charge, :first_use, animation_user, animation_target)
