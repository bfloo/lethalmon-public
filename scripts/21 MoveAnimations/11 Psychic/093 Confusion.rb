ya = Yuki::Animation
# Confusion — psychic waves hitting the target (4 frames, 104x192).
#
# The SE is named confusion_hit because moves/confusion.ogg is the official sound of the
# confusion status (referenced by 100 PokemonSprite.rb) and must not be overwritten.
animation_user = ya.wait(0.1)

frame_waits = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

main_animation = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/confusion', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/confusion_hit'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# The target's sprite ripples under the psychic effect (00 Helpers/003 SpriteWave.rb).
animation_target = ya.parallel(
  main_animation,
  ya.sprite_wave(0.6, :target, amplitude: 0.02)
)

Battle::MoveAnimation.register_specific_animation(:confusion, :first_use, animation_user, animation_target)
