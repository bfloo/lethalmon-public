ya = Yuki::Animation
# Thunder — lightning falls from a cloud onto the target, with a screen shake (4 frames, 104x192).
animation_user = ya.player(ya.wait(0.2), ya.battle_screen_shake(5, 0.07, 4))

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [0, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/thunder', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/thunder'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Paralysis status tint, starting as the bolt strikes.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.25), ya.status_tone(0.7, :target, :paralysis)))

Battle::MoveAnimation.register_specific_animation(:thunder, :first_use, animation_user, animation_target)
