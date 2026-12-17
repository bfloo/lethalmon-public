ya = Yuki::Animation
# Growl — sound waves radiate from the user, with a cry (6 frames of 208x192, zoom 0.5).
frame_waits = [[0, 0.1], [1, 0.1], [2, 0.085], [3, 0.085], [4, 0.085], [5, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/growl', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.5, 0.5),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.send_command_to(:user, :cry),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:growl, :first_use, animation_user, ya.wait(0.1))
