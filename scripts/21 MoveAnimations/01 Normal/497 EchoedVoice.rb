ya = Yuki::Animation
# Echoed Voice — the user's cry, followed by a fainter echo. Registered on the user side
# (6 frames, 208x192).
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.1], [1, 0.1]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }
frame_waits_2 = [[2, 0.085], [3, 0.1], [4, 0.085], [5, 0.1]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/echoed_voice', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.send_command_to(:user, :cry),
    ya.wait(0.1),
    *sprite_frames_1,
    # cry's second argument is dying, not volume: any truthy value replays the cry at a lower
    # pitch, which is what produces the echo.
    ya.send_command_to(:user, :cry, true),
    ya.wait(0.1),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:echoed_voice, :first_use, animation_user, animation_target)
