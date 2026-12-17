ya = Yuki::Animation
# Disable — restraining effect over the user (2 frames of 104x192).
# Zoom (0.25) and the corner anchor point are specific to this sheet; check before reusing it.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.075], [1, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/disable', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 0, 190]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.25, 0.25),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/disable'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:disable, :first_use, animation_user, animation_target)
