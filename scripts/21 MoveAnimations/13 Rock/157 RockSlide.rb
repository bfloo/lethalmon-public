ya = Yuki::Animation
# Rock Slide — rocks fall on the target.
# Multi-target move: the SE lives on the user side so it plays only once.
animation_user = ya.se_play('moves/rock_slide')

frame_waits = [[0, 0.085], [1, 0.085], [2, 0.085], [3, 0.085], [4, 0.085], [5, 0.085], [6, 0.085], [7, 0.085],
               [8, 0.085], [9, 0.085], [10, 0.085], [11, 0.085], [12, 0.085], [13, 0.085], [14, 0.085], [15, 0.085],
               [16, 0.085], [17, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/rock_slide', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 192]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1.25, 1.25),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:rock_slide, :first_use, animation_user, animation_target)
