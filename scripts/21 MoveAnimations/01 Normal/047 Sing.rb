ya = Yuki::Animation
# Sing — lullaby notes float above the user (20 frames of 104x110).
#
# The sheet is 192px tall but only the first 110px of each cell are used; the frame rect and the
# y=162 anchor must stay matched to that 104x110 crop, not the full sheet height.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [4, 0.12], [5, 0.12], [6, 0.12], [7, 0.12],
               [8, 0.12], [9, 0.12], [10, 0.12], [11, 0.12], [12, 0.12], [13, 0.12], [14, 0.12], [15, 0.12],
               [16, 0.12], [17, 0.12], [18, 0.12], [19, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 110), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/sing', :animation], [:set_rect, 0, 0, 104, 110], [:zoom=, 0], [:set_origin, 52, 162]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/sing'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# The note animation plays on the user first; the sleep status tint only reaches the target after.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(1.0), ya.status_tone(1.0, :target, :sleep)))

Battle::MoveAnimation.register_specific_animation(:sing, :first_use, animation_user, animation_target)
