ya = Yuki::Animation
# Will-O-Wisp — ghostly flames around the target (7 frames of 104x192).
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.1], [6, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/will_o_wisp', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/will_o_wisp'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Burn status tint: the wisps wrap the target almost immediately (0.70s animation).
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.25), ya.status_tone(0.6, :target, :burn)))

Battle::MoveAnimation.register_specific_animation(:will_o_wisp, :first_use, animation_user, animation_target)
