ya = Yuki::Animation
# Toxic — bursts of virulent poison hit the target, followed by a badly-poisoned status tint.
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.055], [1, 0.055], [2, 0.075], [3, 0.075], [4, 0.075], [5, 0.075], [6, 0.075], [7, 0.075],
               [8, 0.075], [9, 0.075], [10, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/toxic', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/toxic'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

animation_target = ya.parallel(animation_target, ya.player(ya.wait(0.3), ya.status_tone(0.7, :target, :poison)))

Battle::MoveAnimation.register_specific_animation(:toxic, :first_use, animation_user, animation_target)
