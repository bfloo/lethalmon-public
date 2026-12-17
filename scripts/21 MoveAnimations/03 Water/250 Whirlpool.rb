ya = Yuki::Animation
# Whirlpool — a vortex trapping the target (6 frames, 104x192).
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [2, 0.15], [3, 0.15], [2, 0.15], [3, 0.15],
               [4, 0.15], [5, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/whirlpool', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/whirlpool'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:whirlpool, :first_use, animation_user, animation_target)
