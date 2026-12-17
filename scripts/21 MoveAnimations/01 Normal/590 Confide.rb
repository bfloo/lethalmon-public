ya = Yuki::Animation
# Confide — a whispered secret makes the target lower its guard (5 frames of 104x192).
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.085], [1, 0.1], [2, 0.5], [3, 0.085], [4, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/confide', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.5, 0.5),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/confide'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:confide, :first_use, animation_user, animation_target)
