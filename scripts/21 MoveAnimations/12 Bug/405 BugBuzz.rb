ya = Yuki::Animation
# Bug Buzz — the user emits a shrill buzz, using its own cry as the sound effect.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [2, 0.12],
               [4, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/bug_buzz', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 1.25, 1.25),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.send_command_to(:user, :cry),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:bug_buzz, :first_use, animation_user, animation_target)
