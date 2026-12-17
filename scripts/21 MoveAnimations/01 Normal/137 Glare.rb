ya = Yuki::Animation
# Glare — paralyzing stare from the user (reuses Scary Face's sound effect).
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.11], [1, 0.11], [2, 0.11], [3, 0.11], [4, 0.11], [5, 0.11], [6, 0.11], [7, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/glare', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/scary_face'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Paralysis status tone, timed to when the stare lands.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.4), ya.status_tone(0.8, :target, :paralysis)))

Battle::MoveAnimation.register_specific_animation(:glare, :first_use, animation_user, animation_target)
