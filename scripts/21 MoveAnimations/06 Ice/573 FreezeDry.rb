ya = Yuki::Animation
# Freeze Dry — the cold seizes the target and holds (frame 7 lasts 0.6s) (9 frames, 104x192).
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.18], [1, 0.18], [2, 0.18], [3, 0.18], [4, 0.18], [5, 0.18], [6, 0.25], [7, 0.6],
               [6, 0.15], [8, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/freeze_dry', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/freeze_dry'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Status tone (00 Helpers/005 StatusTone.rb): starts when the cold seizes the target (frame 7,
# which holds for 0.6s) and runs until the SE ends.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(1.2), ya.status_tone(1.2, :target, :freeze)))

Battle::MoveAnimation.register_specific_animation(:freeze_dry, :first_use, animation_user, animation_target)
