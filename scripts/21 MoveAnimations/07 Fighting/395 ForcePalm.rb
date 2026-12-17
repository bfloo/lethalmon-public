ya = Yuki::Animation
# Force Palm — a point-blank shockwave, sprite-sheet driven, plus the user's lunge.
animation_user = ya.player(ya.wait(0.175), ya.user_lunge(0.35, 22, -11))

frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/force_palm', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/force_palm'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Force Palm has a 30% paralysis chance; the status tone follows right on the heels of the
# point-blank impact.
animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.25), ya.status_tone(0.7, :target, :paralysis)))

Battle::MoveAnimation.register_specific_animation(:force_palm, :first_use, animation_user, animation_target)
