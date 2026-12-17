ya = Yuki::Animation
# Light Screen — wall of light shielding the user (10 frames, 104x192).
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.085], [1, 0.085], [2, 0.085], [3, 0.085], [4, 0.085], [5, 0.085], [6, 0.085], [7, 0.085],
               [8, 0.085], [9, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/light_screen', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/light_screen'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:light_screen, :first_use, animation_user, animation_target)
