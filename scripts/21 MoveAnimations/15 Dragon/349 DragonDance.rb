ya = Yuki::Animation
# Dragon Dance — the user performs a draconic dance, its sprite shaking throughout.
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [2, 0.15], [3, 0.15], [2, 0.15], [3, 0.15],
               [4, 0.15], [5, 0.15]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
# The shake covers only the dance itself (frames 2-3 repeating, 0.3s to 1.2s), not the entry or
# exit pose. Lower amplitude and slower cadence than an impact shake: this reads as body tension,
# not a hit taken.
parallel_to_frames = ya.player(ya.wait(0.3), ya.sprite_shake(0.9, :user, 6, 9))

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/dragon_dance', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 152]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/dragon_dance'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:dragon_dance, :first_use, animation_user, animation_target)
