ya = Yuki::Animation
# Thunder Shock — electric jolt on the target (4 frames, 104x192).
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [2, 0.12], [3, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/thunder_shock', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/thunder_shock'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Paralysis status tint, timed to the immediate discharge.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.2), ya.status_tone(0.6, :target, :paralysis)))

Battle::MoveAnimation.register_specific_animation(:thunder_shock, :first_use, animation_user, animation_target)
