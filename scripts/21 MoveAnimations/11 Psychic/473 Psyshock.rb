ya = Yuki::Animation
# Psyshock — a psychic wave materializes on the target (19 frames of 104x192).
# The target's sprite ripples under the psychic effect (00 Helpers/003 SpriteWave.rb).

frame_waits = [[0, 0.055], [1, 0.055], [2, 0.055], [3, 0.055], [4, 0.055], [5, 0.055], [6, 0.055], [7, 0.055],
               [8, 0.055], [9, 0.055], [10, 0.055], [11, 0.055], [12, 0.055], [13, 0.055], [14, 0.055], [15, 0.055],
               [16, 0.055], [17, 0.055], [18, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/psyshock', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.65, 0.65),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/psyshock'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

animation_user = ya.wait(0.1)
animation_target = ya.parallel(
  main_animation,
  ya.sprite_wave(1.1, :target)
)

Battle::MoveAnimation.register_specific_animation(:psyshock, :first_use, animation_user, animation_target)
