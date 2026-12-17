ya = Yuki::Animation
# Ice Fang — icy fangs on the target plus the user's lunge (15 frames, 104x192).
animation_user = ya.user_lunge(0.35, 22, -11)

frame_waits = [[0, 0.055], [1, 0.055], [2, 0.055], [3, 0.055], [4, 0.055], [5, 0.055], [6, 0.055], [7, 0.055],
               [8, 0.055], [9, 0.055], [10, 0.055], [11, 0.055], [12, 0.055], [13, 0.055], [14, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/ice_fang', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/ice_fang'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Status tone (00 Helpers/005 StatusTone.rb): freeze bite.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.25), ya.status_tone(0.7, :target, :freeze)))

Battle::MoveAnimation.register_specific_animation(:ice_fang, :first_use, animation_user, animation_target)
