ya = Yuki::Animation
# Destiny Bond — a ghostly light pulses above the user against a dimmed background.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.15], [1, 0.15], [0, 0.15], [1, 0.15], [0, 0.15], [1, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/destiny_bond', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/destiny_bond'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# The background dim must live on the user side: the engine duplicates the target-side
# animation per target in double battles.
animation_user = ya.parallel(
  main_animation,
  ya.player(
    ya.background_dim(0.3, 0, 0.5),
    ya.wait(0.4),
    ya.background_dim(0.35, 0.5, 0),
    ya.send_command_to(:background, :dim=, 0)
  )
)

Battle::MoveAnimation.register_specific_animation(:destiny_bond, :first_use, animation_user, animation_target)
